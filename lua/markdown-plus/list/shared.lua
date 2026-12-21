-- Shared utilities for list handling modules
local parser = require("markdown-plus.list.parser")
local code_block_parser = require("markdown-plus.code_block.parser")
local M = {}

-- Constants for list types that support renumbering
M.ORDERABLE_LIST_TYPES = {
  "ordered",
  "letter_lower",
  "letter_upper",
  "ordered_paren",
  "letter_lower_paren",
  "letter_upper_paren",
}

-- Constants for delimiters
M.DELIMITER_DOT = "."
M.DELIMITER_PAREN = ")"

-- Maximum number of lines to look back when searching for parent list item
M.MAX_PARENT_LOOKBACK = 20

-- Whitespace behavior between a list marker and its content.
-- "single" reproduces the historical single-space layout; "shiftwidth" pads so
-- content aligns to a `whitespace_width` block (relative to the item's indent).
local whitespace_mode = "single"
local whitespace_width = 4

---Configure marker-to-content whitespace behavior from list config
---@param list_config markdown-plus.InternalListConfig|nil
---@return nil
function M.set_whitespace_config(list_config)
  if list_config and list_config.whitespace == "shiftwidth" then
    whitespace_mode = "shiftwidth"
  else
    whitespace_mode = "single"
  end

  local width = list_config and list_config.whitespace_width
  if type(width) == "number" and width >= 1 then
    whitespace_width = math.floor(width)
  else
    whitespace_width = 4
  end
end

---Compute the whitespace that should follow a list marker before its content.
---In "single" mode this is always one space (byte-identical to the historical
---behavior). In "shiftwidth" mode the pad aligns content to a `whitespace_width`
---block relative to the item's indentation, always returning at least one space.
---@param marker string The full marker (e.g. "1.", "- [x]") whose trailing pad is needed
---@return string spaces The whitespace string to place after the marker
function M.spaces_after_marker(marker)
  if whitespace_mode ~= "shiftwidth" then
    return " "
  end
  local width = whitespace_width
  local pad = width - (#marker % width)
  return string.rep(" ", pad)
end

---Check if a list type is orderable (supports renumbering)
---@param list_type string List type to check
---@return boolean True if the list type is orderable
function M.is_orderable_type(list_type)
  for _, otype in ipairs(M.ORDERABLE_LIST_TYPES) do
    if list_type == otype then
      return true
    end
  end
  return false
end

---Extract content from a list line after the marker
---@param line string The line to extract from
---@param list_info table List information
---@return string Content after the marker
function M.extract_list_content(line, list_info)
  local marker_end = #list_info.indent + #list_info.full_marker
  return line:sub(marker_end + 1):match("^%s*(.*)") or ""
end

---Calculate the column position where list content starts (after marker and checkbox)
---Note: full_marker already includes checkbox if present (e.g., "- [x]", "1. [ ]")
---Honors the configured marker-to-content whitespace (see set_whitespace_config).
---@param list_info table List information
---@return number The column position where content starts
function M.get_content_start_col(list_info)
  local spaces = M.spaces_after_marker(list_info.full_marker)
  return #list_info.indent + #list_info.full_marker + #spaces
end

---Column where a child of this item must start to nest under it (CommonMark list items).
---This is the item's content column as written in the buffer: indent + marker + the 1-4
---spaces that follow it. A checkbox is part of the item's content, so it does not count.
---With no content, or 5+ spaces (indented code), CommonMark treats it as one space.
---@param line string The item's line
---@param list_info markdown-plus.ListInfo Parsed info for that line
---@return number column 0-based column a nested child should start at
function M.get_nesting_col(line, list_info)
  local marker_end = #list_info.indent + #list_info.marker
  local rest = line:sub(marker_end + 1)
  local spaces = #(rest:match("^ *") or "")
  if spaces == 0 or spaces > 4 or spaces == #rest then
    spaces = 1
  end
  return marker_end + spaces
end

---Find the rows holding fenced code content in a line map, so list scans can skip list-like
---lines inside code. Fence delimiter rows are not included: they are ordinary text to the scans.
---The fence state is tracked from the first row of the window that contains `last_row`.
---@param lines table<number, string> Sparse absolute-row line map
---@param last_row number Last row to classify (1-indexed)
---@return table<number, boolean> code_rows Set of rows inside fenced code
function M.get_code_rows(lines, last_row)
  local first_row = last_row
  while lines[first_row - 1] do
    first_row = first_row - 1
  end

  local code_rows = {}
  local open_fence = nil
  for i = first_row, last_row do
    local line = lines[i]
    if not line then
      break
    end

    if open_fence then
      if code_block_parser.parse_closing_fence(line, open_fence) then
        open_fence = nil
      else
        code_rows[i] = true
      end
    else
      open_fence = code_block_parser.parse_opening_fence(line)
    end
  end

  return code_rows
end

---Check whether a line starts a block that can interrupt a paragraph, so it cannot be a lazy
---continuation line: an ATX heading, a blockquote, a code fence, or a thematic break.
---@param line string
---@return boolean
local function starts_block(line)
  if line:match("^%s*#+%s") or line:match("^%s*#+$") or line:match("^%s*>") then
    return true
  end
  if line:match("^%s*```") or line:match("^%s*~~~") then
    return true
  end
  local compact = line:gsub("%s", "")
  return compact:match("^%-%-%-+$") ~= nil or compact:match("^%*%*%*+$") ~= nil or compact:match("^___+$") ~= nil
end

---Find the list item that owns a lazy continuation line, i.e. text that wraps an item's
---paragraph without being indented to its content column. Walks up the unbroken paragraph
---(no blank lines, no block starts) that `row` belongs to and returns the row of the list item
---that opens it.
---@param row number Row of the unindented text line (1-indexed)
---@param lines table<number, string> Sparse absolute-row line map (missing keys stop scan)
---@return number|nil owner_row Row of the owning list item, or nil if the text is not lazy
local function find_lazy_continuation_owner(row, lines)
  for i = row, 1, -1 do
    local line = lines[i]
    if not line or line:match("^%s*$") or starts_block(line) then
      return nil
    end
    if i < row and parser.parse_list_line(line, i) then
      return i
    end
  end
  return nil
end

---Find the previous list item at the same indent, i.e. the item a <Tab> would nest under.
---Scans backward from `row - 1` over deeper items, continuation text (including lazy
---continuation lines) and blank lines; stops at a shallower list item (that is the parent, so
---there is no sibling) or at less-or-equally indented non-list text (the list ended).
---@param row number Current row number (1-indexed)
---@param indent number Indent width of the current item
---@param lines table<number, string> Sparse absolute-row line map (missing keys stop scan)
---@return markdown-plus.ListInfo|nil list_info Sibling list info, or nil if none
---@return string|nil line Sibling line text
---@return number|nil sibling_row Sibling row number (1-indexed)
function M.find_previous_sibling(row, indent, lines)
  local code_rows = M.get_code_rows(lines, row - 1)
  local i = row - 1
  while lines[i] do
    local line = lines[i]
    -- Fenced code content is skipped: it is neither a list item nor text that ends the list.
    local list_info = not code_rows[i] and parser.parse_list_line(line, i)
    if list_info then
      if #list_info.indent == indent then
        return list_info, line, i
      end
      if #list_info.indent < indent then
        break
      end
    elseif not code_rows[i] and not line:match("^%s*$") and #(line:match("^(%s*)") or "") <= indent then
      local owner = find_lazy_continuation_owner(i, lines)
      if not owner then
        break
      end
      i = owner + 1 -- resume the scan at the item that owns this paragraph
    end
    i = i - 1
  end

  return nil
end

---Column a new child of a list item should start at. If the item already has children, use
---their indent, so the new child joins them as a sibling; the plugin compares indents exactly,
---so any other width would start a separate level. Otherwise use the item's content column.
---Existing children only count when they sit where CommonMark allows a child: from the content
---column to 3 spaces past it (4 or more past it is indented code).
---@param item_row number Row of the item (1-indexed)
---@param item_line string The item's line
---@param item_info markdown-plus.ListInfo Parsed info for that line
---@param end_row number Last row to scan for existing children (1-indexed)
---@param lines table<number, string> Sparse absolute-row line map (missing keys stop scan)
---@return number column 0-based column a new child should start at
function M.get_child_col(item_row, item_line, item_info, end_row, lines)
  local nesting_col = M.get_nesting_col(item_line, item_info)
  local code_rows = M.get_code_rows(lines, end_row)
  for i = item_row + 1, end_row do
    local line = lines[i]
    if not line then
      break
    end

    local list_info = not code_rows[i] and parser.parse_list_line(line, i)
    if list_info then
      -- The first list item after this one is its first child if it is deeper.
      local child_indent = #list_info.indent
      if child_indent > #item_info.indent and child_indent >= nesting_col and child_indent <= nesting_col + 3 then
        return child_indent
      end
      break
    end
  end

  return nesting_col
end

---Find the parent list item: the nearest previous list item indented less than `indent`.
---Scans over deeper or same-level items, continuation text (including lazy continuation lines)
---and blank lines; stops at non-list text indented less than `indent` (the list ended).
---@param row number Current row number (1-indexed)
---@param indent number Indent width of the current item
---@param lines table<number, string> Sparse absolute-row line map (missing keys stop scan)
---@return markdown-plus.ListInfo|nil list_info Parent list info, or nil if none
---@return string|nil line Parent line text
function M.find_parent_item(row, indent, lines)
  local code_rows = M.get_code_rows(lines, row - 1)
  local i = row - 1
  while lines[i] do
    local line = lines[i]
    -- Fenced code content is skipped: it is neither a list item nor text that ends the list.
    local list_info = not code_rows[i] and parser.parse_list_line(line, i)
    if list_info then
      if #list_info.indent < indent then
        return list_info, line
      end
    elseif not code_rows[i] and not line:match("^%s*$") and #(line:match("^(%s*)") or "") < indent then
      local owner = find_lazy_continuation_owner(i, lines)
      if not owner then
        break
      end
      i = owner + 1 -- resume the scan at the item that owns this paragraph
    end
    i = i - 1
  end

  return nil
end

---Get the expected marker for a given index and list type
---@param list_type string Type of list (ordered, letter_lower, etc.)
---@param index number 1-based index in the list
---@return string The marker (e.g., "1.", "a)", etc.)
function M.get_marker_for_index(list_type, index)
  if list_type == "ordered" then
    return index .. M.DELIMITER_DOT
  elseif list_type == "ordered_paren" then
    return index .. M.DELIMITER_PAREN
  elseif list_type == "letter_lower" then
    return parser.index_to_letter(index, false) .. M.DELIMITER_DOT
  elseif list_type == "letter_lower_paren" then
    return parser.index_to_letter(index, false) .. M.DELIMITER_PAREN
  elseif list_type == "letter_upper" then
    return parser.index_to_letter(index, true) .. M.DELIMITER_DOT
  elseif list_type == "letter_upper_paren" then
    return parser.index_to_letter(index, true) .. M.DELIMITER_PAREN
  end
  return ""
end

---Marker for an item that <Tab> nests under `sibling`. An ordered item continues the sibling's
---child list, or starts a new one at its first marker ("1.", "a)", ...). GFM allows only lists
---starting with 1 to interrupt paragraphs, so keeping "2." would leave the line as paragraph text
---until the debounced renumber runs. Unordered items, and items with nothing to nest under, keep
---their marker.
---@param list_info markdown-plus.ListInfo Parsed info for the item being nested
---@param sibling markdown-plus.ListInfo|nil The item it nests under, or nil if there is none
---@param new_indent_width number Indent the item is nested at
---@param row number Row of the item (1-indexed)
---@param lines table<number, string> Sparse absolute-row line map (missing keys stop scan)
---@return string marker The full marker, including the item's checkbox if it has one
function M.get_nested_marker(list_info, sibling, new_indent_width, row, lines)
  if not sibling or not M.is_orderable_type(list_info.type) then
    return list_info.full_marker
  end

  local marker
  local last_child = M.find_previous_sibling(row, new_indent_width, lines)
  if last_child and last_child.type == list_info.type then
    marker = parser.get_next_marker(last_child)
  else
    marker = M.get_marker_for_index(list_info.type, 1)
  end
  if list_info.checkbox then
    marker = marker .. " [" .. list_info.checkbox .. "]"
  end
  return marker
end

---Find parent list item by looking upward from current line
---Checks if a line is a continuation line of a list item by looking for a parent
---@param line string The line to check
---@param line_num number The line number (1-indexed)
---@param lines table<number, string> Sparse absolute-row line map (missing keys stop scan)
---@return table|nil, number|nil List info and row number of parent, or nil if not found
function M.find_parent_list_item(line, line_num, lines)
  -- Must be indented
  local indent = line:match("^(%s*)")
  if not indent or #indent == 0 then
    return nil
  end

  -- Must not be a list item itself
  if parser.parse_list_line(line, line_num) then
    return nil
  end

  -- Look upward for a list item with matching content position
  for i = line_num - 1, math.max(1, line_num - M.MAX_PARENT_LOOKBACK), -1 do
    local prev_line = lines[i]
    if not prev_line then
      break
    end

    -- Try to parse as list item
    local list_info = parser.parse_list_line(prev_line, i)
    if list_info then
      -- Calculate where content starts in the list item
      local content_start_col = M.get_content_start_col(list_info)

      -- Check if current line's indentation matches list content position
      if #indent == content_start_col then
        return list_info, i
      end
    end

    -- Stop if we hit a line with less indentation (different block)
    local prev_indent = prev_line:match("^(%s*)")
    if prev_indent and #prev_indent < #indent then
      break
    end
  end

  return nil
end

---Check if a line is a continuation line of a list item
---A continuation line has indentation that matches a list item's content position
---@param line string The line to check
---@param line_num number The line number (1-indexed)
---@param lines table<number, string> Sparse absolute-row line map (missing keys stop scan)
---@return boolean True if the line is a continuation line
function M.is_continuation_line(line, line_num, lines)
  return M.find_parent_list_item(line, line_num, lines) ~= nil
end

return M
