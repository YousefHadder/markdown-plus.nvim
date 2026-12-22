-- Normal mode and backspace handlers for list management
local utils = require("markdown-plus.utils")
local parser = require("markdown-plus.list.parser")
local shared = require("markdown-plus.list.shared")
local handler_utils = require("markdown-plus.list.handler_utils")
local keymap_fallback = require("markdown-plus.keymap_fallback")

local M = {}

---Set module configuration (reserved for future use; keeps facade propagation uniform)
---@param cfg markdown-plus.InternalConfig
---@return nil
function M.set_config(cfg) -- luacheck: no unused args
  -- Normal handler currently delegates all config-dependent behavior to handler_utils.
  -- This stub keeps the set_config interface uniform across all handler sub-modules.
end

---Handle Backspace key
---
---Outside of list-marker context this yields to whatever `<BS>` mapping would otherwise
---have run (mini.pairs and friends), falling back to Neovim's own backspace when there is
---none. Reimplementing deletion here would clobber those mappings and `'backspace'`
---semantics.
---@return nil
function M.handle_backspace()
  local current_line = utils.get_current_line()
  local cursor = utils.get_cursor()
  local row, col = cursor[1], cursor[2]

  -- Check if we're in a list (pass row for treesitter parsing)
  local list_info = parser.parse_list_line(current_line, row)

  if not list_info then
    keymap_fallback.run("i", "<BS>")
    return
  end

  -- If at the start of list content, remove the list marker
  local marker_end_col = shared.get_content_start_col(list_info)
  if col <= marker_end_col and col > #list_info.indent then
    -- Remove list marker, keep content
    local content = shared.extract_list_content(current_line, list_info)
    utils.set_line(row, list_info.indent .. content)
    utils.set_cursor(row, #list_info.indent)
    return
  end

  -- Inside list content: defer so pairs/completion plugins keep working there too
  keymap_fallback.run("i", "<BS>")
end

---Check whether the given row is the last list item at its indentation level.
---Blank lines do not end a list (loose lists separate items with them), so the scan looks
---past them for a sibling; only a shallower item or less-or-equally indented text ends it.
---@param row number Current row (1-indexed)
---@param indent_level number Indentation width in spaces
---@param lines table<number, string> Sparse absolute-row line map
---@param max_scan_row number Maximum row to scan forward
---@return boolean
local function is_last_item_at_indent(row, indent_level, lines, max_scan_row)
  local code_rows = shared.get_code_rows(lines, max_scan_row)
  for i = row + 1, max_scan_row do
    local line = lines[i]
    if not line then
      return true
    end

    -- Fenced code content is skipped: it is neither a list item nor text that ends the list.
    local next_list = not code_rows[i] and parser.parse_list_line(line, i)
    if next_list then
      local next_indent = #next_list.indent
      if next_indent == indent_level then
        return false
      end
      if next_indent < indent_level then
        return true
      end
    elseif not code_rows[i] and not line:match("^%s*$") then
      local line_indent = #(line:match("^(%s*)") or "")
      if line_indent <= indent_level then
        return true
      end
    end
  end

  -- We intentionally bound scanning for performance and assume "last item"
  -- when no sibling or break is found in the lookahead window.
  return true
end

---Handle normal mode 'o' key
---
---Outside of list context this yields to whatever `o` mapping would otherwise have run,
---falling back to Neovim's own open-line when there is none. Reimplementing the open here
---would clobber those mappings plus `'autoindent'` and `'formatoptions'` semantics.
---The count is handed to the fallback so `3o` still opens three lines; a list item is always
---created singly, matching the pre-existing behavior for the in-list case.
---
---With `list.smart_outdent`, `o` on the last item of a nested *unordered* list continues the
---parent ordered item instead: there is no next number to reach for at the child level, so
---stepping back out to the parent is the useful move. A nested *ordered* list is left alone —
---there `o` unambiguously means "the next number in this list", and continuing the parent
---silently abandons the child sequence.
---@return nil
function M.handle_normal_o()
  local current_line = utils.get_current_line()
  local cursor = utils.get_cursor()
  local row = cursor[1]

  -- Check if current line is a list item (pass row for treesitter parsing)
  local list_info = parser.parse_list_line(current_line, row)

  if not list_info then
    keymap_fallback.run("n", "o", { count = vim.v.count1 })
    return
  end

  if handler_utils.smart_outdent_enabled() and not shared.is_orderable_type(list_info.type) then
    local current_indent = #list_info.indent
    local lines, line_count = handler_utils.get_context_lines(row)
    local max_scan_row = math.min(line_count, row + handler_utils.MAX_LAST_ITEM_LOOKAHEAD)

    if current_indent > 0 and is_last_item_at_indent(row, current_indent, lines, max_scan_row) then
      local parent_list = shared.find_parent_item(row, current_indent, lines)

      if parent_list and shared.is_orderable_type(parent_list.type) then
        local next_parent_marker = parser.get_next_marker(parent_list)
        local next_parent_line =
          handler_utils.build_list_prefix(parent_list.indent, next_parent_marker, parent_list.checkbox)

        utils.insert_line(row + 1, next_parent_line)
        utils.set_cursor(row + 1, #next_parent_line)
        vim.cmd("startinsert!")
        return
      end
    end
  end

  -- Create next list item below
  local next_marker = parser.get_next_marker(list_info)
  local next_line = handler_utils.build_list_prefix(list_info.indent, next_marker, list_info.checkbox)

  utils.insert_line(row + 1, next_line)
  utils.set_cursor(row + 1, #next_line)
  vim.cmd("startinsert!")
end

---Handle normal mode 'O' key
---
---Outside of list context this yields to whatever `O` mapping would otherwise have run
---(see `handle_normal_o` for the rationale).
---@return nil
function M.handle_normal_O()
  local current_line = utils.get_current_line()
  local cursor = utils.get_cursor()
  local row = cursor[1]

  -- Check if current line is a list item (pass row for treesitter parsing)
  local list_info = parser.parse_list_line(current_line, row)

  if not list_info then
    keymap_fallback.run("n", "O", { count = vim.v.count1 })
    return
  end

  -- Insert list item above with previous marker
  local prev_marker = parser.get_previous_marker(list_info, row)
  local prev_line = handler_utils.build_list_prefix(list_info.indent, prev_marker, list_info.checkbox)

  utils.insert_line(row, prev_line)
  utils.set_cursor(row, #prev_line)
  vim.cmd("startinsert!")
end

return M
