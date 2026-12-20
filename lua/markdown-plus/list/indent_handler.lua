-- Indent/outdent handlers for list management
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
  -- Indent handler currently delegates all config-dependent behavior to handler_utils.
  -- This stub keeps the set_config interface uniform across all handler sub-modules.
end

---Handle Tab key for indentation
---
---Outside of list context this yields to whatever `<Tab>` mapping would otherwise have run
---(completion, snippets, copilot), falling back to a literal tab when there is none.
---@return nil
function M.handle_tab()
  local current_line = utils.get_current_line()
  local cursor = utils.get_cursor()
  local row, col = cursor[1], cursor[2]

  -- Check if we're in a list
  local list_info = parser.parse_list_line(current_line, row)

  if not list_info then
    -- Not in a list: defer to the mapping we are shadowing
    keymap_fallback.run("i", "<Tab>")
    return
  end

  -- Nest under the previous sibling: CommonMark only treats the item as its child when it
  -- starts at the sibling's content column, and if the sibling already has children the item
  -- joins them at their indent.
  local lines, _ = handler_utils.get_context_lines(row, handler_utils.CONTEXT_LOOKBACK, 0)
  local sibling, sibling_line, sibling_row = shared.find_previous_sibling(row, #list_info.indent, lines)
  local new_indent_width
  if sibling then
    new_indent_width = shared.get_child_col(sibling_row, sibling_line, sibling, row - 1, lines)
  else
    -- Nothing to nest under: fall back to shiftwidth, but stay within 3 spaces of where the
    -- list may start. From 4 spaces on, GFM no longer reads the line as a list item.
    local parent, parent_line = shared.find_parent_item(row, #list_info.indent, lines)
    local max_indent = (parent and shared.get_nesting_col(parent_line, parent) or 0) + 3
    new_indent_width = math.min(#list_info.indent + vim.fn.shiftwidth(), max_indent)
  end
  -- An item already past the limit stays where it is
  local added = math.max(0, new_indent_width - #list_info.indent)

  local new_indent = list_info.indent .. string.rep(" ", added)
  local content = shared.extract_list_content(current_line, list_info)
  local new_marker = list_info.full_marker

  -- Continue the sibling's child list, or start a new one at its first marker. GFM only lets an
  -- ordered list interrupt a paragraph when it starts at 1, so keeping "2." here would leave the
  -- line as paragraph text until the debounced renumber runs.
  if sibling and shared.is_orderable_type(list_info.type) then
    local last_child = shared.find_previous_sibling(row, new_indent_width, lines)
    if last_child and last_child.type == list_info.type then
      new_marker = parser.get_next_marker(last_child)
    else
      new_marker = shared.get_marker_for_index(list_info.type, 1)
    end
    if list_info.checkbox then
      new_marker = new_marker .. " [" .. list_info.checkbox .. "]"
    end
  end

  local new_line = new_indent .. new_marker .. shared.spaces_after_marker(new_marker) .. content

  utils.set_line(row, new_line)

  -- Adjust cursor position. Account for marker-length and pad-length changes so the
  -- cursor tracks the content column under any whitespace mode.
  local marker_delta = #new_marker - #list_info.full_marker
  local pad_delta = #shared.spaces_after_marker(new_marker) - #shared.spaces_after_marker(list_info.full_marker)
  utils.set_cursor(row, col + added + marker_delta + pad_delta)
end

---Handle Shift+Tab key for outdentation
---
---Outside of list context this yields to whatever `<S-Tab>` mapping would otherwise have run
---(completion, snippet jump-back), falling back to the raw key when there is none.
---@return nil
function M.handle_shift_tab()
  local current_line = utils.get_current_line()
  local cursor = utils.get_cursor()
  local row, col = cursor[1], cursor[2]

  -- Check if we're in a list (pass row for treesitter parsing)
  local list_info = parser.parse_list_line(current_line, row)

  if not list_info then
    -- Not a list line: defer to the mapping we are shadowing
    keymap_fallback.run("i", "<S-Tab>")
    return
  end

  -- Can't outdent if already at root level
  if #list_info.indent == 0 then
    return
  end

  -- Return to the parent's indent. Children sit at the parent's content column, which is
  -- rarely a multiple of shiftwidth (3 under "1. "), so subtracting shiftwidth would land
  -- between levels. Without a parent, fall back to shiftwidth.
  local lines, _ = handler_utils.get_context_lines(row, handler_utils.CONTEXT_LOOKBACK, 0)
  local parent = shared.find_parent_item(row, #list_info.indent, lines)
  local remove = parent and (#list_info.indent - #parent.indent) or math.min(vim.fn.shiftwidth(), #list_info.indent)
  local new_indent = list_info.indent:sub(1, #list_info.indent - remove)
  local content = shared.extract_list_content(current_line, list_info)
  local new_marker = list_info.full_marker

  if handler_utils.smart_outdent_enabled() and parent and shared.is_orderable_type(parent.type) then
    new_marker = parser.get_next_marker(parent)
    if list_info.checkbox then
      new_marker = new_marker .. " [" .. list_info.checkbox .. "]"
    end
  end

  local new_line = new_indent .. new_marker .. shared.spaces_after_marker(new_marker) .. content

  utils.set_line(row, new_line)

  -- Adjust cursor position. Account for marker-length and pad-length changes so the
  -- cursor tracks the content column under any whitespace mode.
  local marker_delta = #new_marker - #list_info.full_marker
  local pad_delta = #shared.spaces_after_marker(new_marker) - #shared.spaces_after_marker(list_info.full_marker)
  local new_col = math.max(0, col - remove + marker_delta + pad_delta)
  utils.set_cursor(row, new_col)
end

return M
