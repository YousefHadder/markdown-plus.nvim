---Test suite for markdown-plus.nvim list management
---Tests list parsing, empty list detection, and list continuation
---@diagnostic disable: undefined-field
local list = require("markdown-plus.list")
local insert_mode = require("spec.helpers.insert_mode")

describe("markdown-plus list management", function()
  local buf

  ---Helper to parse a line by putting it in the buffer first
  ---@param line string The line to parse
  ---@param row? number Optional row (defaults to 1)
  ---@return markdown-plus.ListInfo|nil
  local function parse_line(line, row)
    row = row or 1
    -- Ensure buffer has enough lines for the target row
    local line_count = vim.api.nvim_buf_line_count(buf)
    if row > line_count then
      local padding = {}
      for _ = 1, row - line_count do
        table.insert(padding, "")
      end
      vim.api.nvim_buf_set_lines(buf, line_count, line_count, false, padding)
    end
    vim.api.nvim_buf_set_lines(buf, row - 1, row, false, { line })
    return list.parse_list_line(line, row)
  end

  before_each(function()
    buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].filetype = "markdown"
    vim.api.nvim_set_current_buf(buf)
  end)

  after_each(function()
    -- Handlers that yield to `keymap_fallback` (and `skip_in_codeblock` inside a code block)
    -- queue their keys via `nvim_feedkeys` instead of editing the buffer. A spec that calls
    -- such a handler directly never drives a key-processing burst, so those keys sit in the
    -- typeahead and would be flushed by the first burst a *later* spec performs — landing in
    -- the wrong buffer. Cancel any pending `startinsert` and drain the typeahead here, once,
    -- rather than per-describe.
    vim.cmd("stopinsert")
    vim.api.nvim_feedkeys("", "x", false)
    vim.cmd("stopinsert")

    if vim.api.nvim_buf_is_valid(buf) then
      vim.api.nvim_buf_delete(buf, { force = true })
    end
  end)

  describe("parse_list_line", function()
    it("parses unordered list items", function()
      local info = parse_line("- List item")
      assert.is_not_nil(info)
      assert.are.equal("unordered", info.type)
      assert.are.equal("-", info.marker)
    end)

    it("parses ordered list items", function()
      local info = parse_line("1. List item")
      assert.is_not_nil(info)
      assert.are.equal("ordered", info.type)
    end)

    it("parses parenthesized ordered list items", function()
      local info = parse_line("1) List item")
      assert.is_not_nil(info)
      assert.are.equal("ordered_paren", info.type)
      assert.are.equal("1)", info.marker)
    end)

    it("parses parenthesized lowercase letter list items", function()
      local info = parse_line("a) List item")
      assert.is_not_nil(info)
      assert.are.equal("letter_lower_paren", info.type)
      assert.are.equal("a)", info.marker)
    end)

    it("parses parenthesized uppercase letter list items", function()
      local info = parse_line("A) List item")
      assert.is_not_nil(info)
      assert.are.equal("letter_upper_paren", info.type)
      assert.are.equal("A)", info.marker)
    end)

    it("parses task list items", function()
      local info = parse_line("- [ ] Unchecked task")
      assert.is_not_nil(info)
      assert.is_not_nil(info.checkbox)
    end)

    it("parses parenthesized ordered task list items", function()
      local info = parse_line("1) [ ] Unchecked task")
      assert.is_not_nil(info)
      assert.are.equal("ordered_paren", info.type)
      assert.is_not_nil(info.checkbox)
    end)

    it("parses letter_lower list items", function()
      local result = parse_line("  a. item")
      assert.is_not_nil(result)
      assert.equal("letter_lower", result.type)
      assert.equal("a.", result.marker)
      assert.equal("  ", result.indent)
    end)

    it("parses letter_upper list items", function()
      local result = parse_line("  A. item")
      assert.is_not_nil(result)
      assert.equal("letter_upper", result.type)
      assert.equal("A.", result.marker)
      assert.equal("  ", result.indent)
    end)

    it("returns nil for non-list lines", function()
      local info = parse_line("Not a list")
      assert.is_nil(info)
    end)

    it("parses empty ordered list items without trailing space", function()
      local info = parse_line("3.")
      assert.is_not_nil(info)
      assert.are.equal("ordered", info.type)
      assert.are.equal("3.", info.marker)
    end)

    it("parses empty unordered list items without trailing space", function()
      local info = parse_line("-")
      assert.is_not_nil(info)
      assert.are.equal("unordered", info.type)
    end)

    it("parses empty letter list items without trailing space", function()
      local info = parse_line("a.")
      assert.is_not_nil(info)
      assert.are.equal("letter_lower", info.type)
    end)

    it("parses empty parenthesized ordered list items without trailing space", function()
      local info = parse_line("1)")
      assert.is_not_nil(info)
      assert.are.equal("ordered_paren", info.type)
    end)

    it("parses empty uppercase letter list items without trailing space", function()
      local info = parse_line("A.")
      assert.is_not_nil(info)
      assert.are.equal("letter_upper", info.type)
    end)

    it("parses empty parenthesized letter list items without trailing space", function()
      local lower = parse_line("a)")
      assert.is_not_nil(lower)
      assert.are.equal("letter_lower_paren", lower.type)

      local upper = parse_line("A)")
      assert.is_not_nil(upper)
      assert.are.equal("letter_upper_paren", upper.type)
    end)

    it("does not parse decimal numbers as list items", function()
      assert.is_nil(parse_line("1.0 is the release"))
      assert.is_nil(parse_line("3.14159"))
      assert.is_nil(parse_line("99.9% of cases"))
    end)

    it("preserves uppercase checkbox state", function()
      local info = parse_line("- [X] Task")
      assert.is_not_nil(info)
      assert.are.equal("X", info.checkbox)
    end)

    it("preserves lowercase checkbox state", function()
      local info = parse_line("- [x] Task")
      assert.is_not_nil(info)
      assert.are.equal("x", info.checkbox)
    end)

    it("preserves unchecked checkbox state", function()
      local info = parse_line("- [ ] Task")
      assert.is_not_nil(info)
      assert.are.equal(" ", info.checkbox)
    end)

    it("falls back to regex when no row is provided", function()
      local info = list.parse_list_line("- item")
      assert.is_not_nil(info)
      assert.are.equal("unordered", info.type)
      assert.are.equal("-", info.marker)
    end)

    it("falls back to regex for ordered list when no row is provided", function()
      local info = list.parse_list_line("1. item")
      assert.is_not_nil(info)
      assert.are.equal("ordered", info.type)
    end)
  end)

  describe("is_empty_list_item", function()
    it("detects empty list items", function()
      local info = parse_line("- ")
      local is_empty = list.is_empty_list_item("- ", info)
      assert.is_true(is_empty)
    end)

    it("detects non-empty list items", function()
      local info = parse_line("- Content")
      local is_empty = list.is_empty_list_item("- Content", info)
      assert.is_false(is_empty)
    end)
  end)

  describe("index_to_letter", function()
    it("converts indices to lowercase letters", function()
      assert.are.equal("a", list.index_to_letter(1, false))
      assert.are.equal("b", list.index_to_letter(2, false))
      assert.are.equal("z", list.index_to_letter(26, false))
    end)

    it("converts indices to uppercase letters", function()
      assert.are.equal("A", list.index_to_letter(1, true))
      assert.are.equal("B", list.index_to_letter(2, true))
      assert.are.equal("Z", list.index_to_letter(26, true))
    end)
  end)

  describe("find_list_groups", function()
    it("finds simple ordered list as single group", function()
      local lines = {
        "1. First",
        "2. Second",
        "3. Third",
      }
      local groups = list.find_list_groups(lines)
      assert.are.equal(1, #groups)
      assert.are.equal(3, #groups[1].items)
      assert.are.equal(0, groups[1].indent)
      assert.are.equal("ordered", groups[1].list_type)
    end)

    it("separates nested ordered lists into distinct groups", function()
      local lines = {
        "1. A",
        "    1. B",
        "    2. C",
        "2. D",
        "    3. E",
        "    4. F",
        "3. G",
      }
      local groups = list.find_list_groups(lines)

      -- Should have 3 groups:
      -- 1. Top level (lines 1, 4, 7: A, D, G) - continuous group
      -- 2. First nested (lines 2, 3: B, C)
      -- 3. Second nested (lines 5, 6: E, F) - separated from first nested
      assert.are.equal(3, #groups)

      -- Verify first group (top level - all items)
      assert.are.equal(0, groups[1].indent)
      assert.are.equal(3, #groups[1].items)
      assert.are.equal(1, groups[1].items[1].line_num)
      assert.are.equal(4, groups[1].items[2].line_num)
      assert.are.equal(7, groups[1].items[3].line_num)

      -- Verify second group (first nested)
      assert.are.equal(4, groups[2].indent)
      assert.are.equal(2, #groups[2].items)
      assert.are.equal(2, groups[2].items[1].line_num)
      assert.are.equal(3, groups[2].items[2].line_num)

      -- Verify third group (second nested - separate from first)
      assert.are.equal(4, groups[3].indent)
      assert.are.equal(2, #groups[3].items)
      assert.are.equal(5, groups[3].items[1].line_num)
      assert.are.equal(6, groups[3].items[2].line_num)
    end)

    it("handles nested letter lists correctly", function()
      local lines = {
        "a. First",
        "    a. Nested 1",
        "    b. Nested 2",
        "b. Second",
        "    c. Nested 3",
        "    d. Nested 4",
      }
      local groups = list.find_list_groups(lines)

      -- Should have 3 groups (top-level continuous, then two nested groups)
      assert.are.equal(3, #groups)

      -- Verify groups are separated correctly
      assert.are.equal("letter_lower", groups[1].list_type)
      assert.are.equal(0, groups[1].indent)
      assert.are.equal(2, #groups[1].items) -- a. First, b. Second
      assert.are.equal("letter_lower", groups[2].list_type)
      assert.are.equal(4, groups[2].indent)
      assert.are.equal(2, #groups[2].items) -- First nested group
      assert.are.equal(2, #groups[3].items) -- Second nested group
    end)

    it("handles three-level nesting", function()
      local lines = {
        "1. Level 1",
        "    1. Level 2",
        "        1. Level 3",
        "        2. Level 3",
        "    2. Level 2",
        "2. Level 1",
      }
      local groups = list.find_list_groups(lines)

      -- Should have 3 groups (L1 continuous, L2 continuous, L3)
      assert.are.equal(3, #groups)
      assert.are.equal(0, groups[1].indent)
      assert.are.equal(2, #groups[1].items) -- Both L1 items
      assert.are.equal(4, groups[2].indent)
      assert.are.equal(2, #groups[2].items) -- Both L2 items
      assert.are.equal(8, groups[3].indent)
      assert.are.equal(2, #groups[3].items) -- Both L3 items
    end)

    it("handles parenthesized ordered lists", function()
      local lines = {
        "1) A",
        "    1) B",
        "    2) C",
        "2) D",
        "    3) E",
        "    4) F",
      }
      local groups = list.find_list_groups(lines)

      assert.are.equal(3, #groups)
      assert.are.equal("ordered_paren", groups[1].list_type)
      assert.are.equal(2, #groups[1].items) -- Top level: A, D
      assert.are.equal("ordered_paren", groups[2].list_type)
      assert.are.equal(2, #groups[2].items) -- First nested: B, C
      assert.are.equal("ordered_paren", groups[3].list_type)
      assert.are.equal(2, #groups[3].items) -- Second nested: E, F
    end)

    it("separates groups when encountering non-list content", function()
      local lines = {
        "1. First",
        "2. Second",
        "",
        "Some text",
        "",
        "1. Third",
        "2. Fourth",
      }
      local groups = list.find_list_groups(lines)

      -- Should have 2 groups separated by non-list content
      assert.are.equal(2, #groups)
      assert.are.equal(2, #groups[1].items)
      assert.are.equal(2, #groups[2].items)
    end)

    it("separates ordered groups when encountering unordered list items", function()
      local lines = {
        "1. First ordered",
        "- Unordered item",
        "2. Second ordered",
      }
      local groups = list.find_list_groups(lines)

      -- Should have 2 ordered groups separated by unordered item
      -- (unordered items are not tracked but should break ordered groups)
      assert.are.equal(2, #groups)
      assert.are.equal(1, #groups[1].items)
      assert.are.equal(1, groups[1].items[1].line_num)
      assert.are.equal(1, #groups[2].items)
      assert.are.equal(3, groups[2].items[1].line_num)
    end)

    it("separates groups when different list marker types are used", function()
      local lines = {
        "1. Dot ordered",
        "2. Dot ordered",
        "1) Paren ordered",
        "2) Paren ordered",
      }
      local groups = list.find_list_groups(lines)

      -- Should have 2 groups (dot and paren are different types)
      assert.are.equal(2, #groups)
      assert.are.equal("ordered", groups[1].list_type)
      assert.are.equal(2, #groups[1].items)
      assert.are.equal("ordered_paren", groups[2].list_type)
      assert.are.equal(2, #groups[2].items)
    end)

    it("separates groups when multiple unordered items interrupt", function()
      local lines = {
        "1. A",
        "- B",
        "- C",
        "2. D",
      }
      local groups = list.find_list_groups(lines)

      -- Should have 2 ordered groups
      assert.are.equal(2, #groups)
      assert.are.equal(1, #groups[1].items) -- 1. A
      assert.are.equal(1, #groups[2].items) -- 2. D
    end)

    it("does not break parent group when nested unordered item is encountered", function()
      local lines = {
        "1. Hello",
        "  - Hi",
        "1. Hola",
      }
      local groups = list.find_list_groups(lines)

      -- Should have 1 ordered group with 2 items (nested unordered doesn't break parent)
      assert.are.equal(1, #groups)
      assert.are.equal("ordered", groups[1].list_type)
      assert.are.equal(0, groups[1].indent)
      assert.are.equal(2, #groups[1].items)
      assert.are.equal(1, groups[1].items[1].line_num) -- 1. Hello
      assert.are.equal(3, groups[1].items[2].line_num) -- 1. Hola
    end)

    it("separates groups when encountering blank lines", function()
      local lines = {
        "1. A",
        "2. B",
        "",
        "3. C",
        "4. D",
      }
      local groups = list.find_list_groups(lines)

      -- Should have 2 groups separated by blank line
      assert.are.equal(2, #groups)
      assert.are.equal(2, #groups[1].items)
      assert.are.equal(1, groups[1].items[1].line_num)
      assert.are.equal(2, groups[1].items[2].line_num)
      assert.are.equal(2, #groups[2].items)
      assert.are.equal(4, groups[2].items[1].line_num)
      assert.are.equal(5, groups[2].items[2].line_num)
    end)

    it("handles multiple blank lines between lists", function()
      local lines = {
        "1. First",
        "",
        "",
        "2. Second",
      }
      local groups = list.find_list_groups(lines)

      -- Should have 2 groups
      assert.are.equal(2, #groups)
      assert.are.equal(1, #groups[1].items)
      assert.are.equal(1, #groups[2].items)
    end)

    it("handles blank lines in nested lists", function()
      local lines = {
        "1. A",
        "    1. B",
        "",
        "    2. C",
        "2. D",
      }
      local groups = list.find_list_groups(lines)

      -- Blank line terminates all active groups (at all indentation levels), resulting in 4 separate groups
      assert.are.equal(4, #groups)
      assert.are.equal(0, groups[1].indent)
      assert.are.equal(1, #groups[1].items) -- A only
      assert.are.equal(4, groups[2].indent)
      assert.are.equal(1, #groups[2].items) -- B only
      assert.are.equal(4, groups[3].indent)
      assert.are.equal(1, #groups[3].items) -- C only
      assert.are.equal(0, groups[4].indent)
      assert.are.equal(1, #groups[4].items) -- D only
    end)

    it("merges parent ordered groups fragmented by nested children and blank lines", function()
      local lines = {
        "1. Parent",
        "  - Child item",
        "",
        "2. Next parent",
      }

      local groups = list.find_list_groups(lines)

      assert.are.equal(1, #groups)
      assert.are.equal("ordered", groups[1].list_type)
      assert.are.equal(2, #groups[1].items)
      assert.are.equal(1, groups[1].items[1].line_num)
      assert.are.equal(4, groups[1].items[2].line_num)
    end)

    it("does not merge groups when intervening content is at parent indent", function()
      local lines = {
        "1. Parent",
        "  - Child item",
        "Paragraph break",
        "2. Next parent",
      }

      local groups = list.find_list_groups(lines)

      assert.are.equal(2, #groups)
      assert.are.equal(1, groups[1].items[1].line_num)
      assert.are.equal(4, groups[2].items[1].line_num)
    end)

    it("treats indented backtick fenced code blocks as non-breaking", function()
      local lines = {
        "1. First",
        "2. Second",
        "",
        "    ```bash",
        "    echo hello",
        "    ```",
        "",
        "3. Third",
      }
      local groups = list.find_list_groups(lines)

      -- Indented code block is nested content; list stays continuous
      assert.are.equal(1, #groups)
      assert.are.equal(3, #groups[1].items)
      assert.are.equal(1, groups[1].items[1].line_num)
      assert.are.equal(2, groups[1].items[2].line_num)
      assert.are.equal(8, groups[1].items[3].line_num)
    end)

    it("treats indented tilde fenced code blocks as non-breaking", function()
      local lines = {
        "1. First",
        "2. Second",
        "",
        "    ~~~python",
        "    print('hi')",
        "    ~~~",
        "",
        "3. Third",
      }
      local groups = list.find_list_groups(lines)

      assert.are.equal(1, #groups)
      assert.are.equal(3, #groups[1].items)
    end)

    it("treats non-indented fenced code blocks as list-breaking", function()
      local lines = {
        "1. First",
        "2. Second",
        "",
        "```",
        "code here",
        "```",
        "",
        "3. Third",
      }
      local groups = list.find_list_groups(lines)

      -- Non-indented code block at column 0 breaks list into 2 groups
      assert.are.equal(2, #groups)
      assert.are.equal(2, #groups[1].items)
      assert.are.equal(1, #groups[2].items)
    end)

    it("treats non-indented fenced code blocks without blank lines as list-breaking", function()
      local lines = {
        "1. First",
        "2. Second",
        "```",
        "code here",
        "```",
        "3. Third",
      }
      local groups = list.find_list_groups(lines)

      -- Non-indented code block at column 0 breaks list even without blank lines
      assert.are.equal(2, #groups)
      assert.are.equal(2, #groups[1].items)
      assert.are.equal(1, #groups[2].items)
      assert.are.equal(6, groups[2].items[1].line_num)
    end)

    it("does not close backtick fence with tilde closer", function()
      local lines = {
        "1. First",
        "    ```",
        "    ~~~",
        "    ```",
        "2. Second",
      }
      local groups = list.find_list_groups(lines)

      -- ~~~ does not close a ``` block; ``` on line 4 closes it
      assert.are.equal(1, #groups)
      assert.are.equal(2, #groups[1].items)
    end)

    it("does not close fence with shorter closer", function()
      local lines = {
        "1. First",
        "    ````",
        "    ```",
        "    ````",
        "2. Second",
      }
      local groups = list.find_list_groups(lines)

      -- ``` (3 chars) cannot close ```` (4 chars); ```` on line 4 closes it
      assert.are.equal(1, #groups)
      assert.are.equal(2, #groups[1].items)
    end)

    it("does not close fence when closer has trailing non-whitespace text", function()
      local lines = {
        "1. First",
        "    ```",
        "    ```not-a-closer",
        "    ```",
        "2. Second",
      }
      local groups = list.find_list_groups(lines)

      -- ```not-a-closer is not a valid closer per CommonMark §4.5;
      -- only the ``` on line 4 closes the block
      assert.are.equal(1, #groups)
      assert.are.equal(2, #groups[1].items)
      assert.are.equal(1, groups[1].items[1].line_num)
      assert.are.equal(5, groups[1].items[2].line_num)
    end)

    it("treats 1-3 space indented fenced code blocks as non-breaking", function()
      local lines = {
        "1. First",
        "2. Second",
        " ```",
        " code",
        " ```",
        "3. Third",
      }
      local groups = list.find_list_groups(lines)

      -- Fences indented 1+ spaces adjacent to list items are nested content
      -- (list marker width determines nesting, not standalone 0-3 rule)
      assert.are.equal(1, #groups)
      assert.are.equal(3, #groups[1].items)
    end)

    it("treats 3-space indented code block (list continuation) as non-breaking", function()
      -- Real-world case: "1. " = 3 chars, so continuation content is at 3 spaces
      local lines = {
        "1. first",
        "2. second",
        "   ```bash",
        '   echo "Hello"',
        "   ```",
        "3. Hello",
      }
      local groups = list.find_list_groups(lines)

      assert.are.equal(1, #groups)
      assert.are.equal(3, #groups[1].items)
    end)

    it("handles indented code block without surrounding blank lines", function()
      local lines = {
        "1. First",
        "2. Second",
        "    ```",
        "    code",
        "    ```",
        "3. Third",
      }
      local groups = list.find_list_groups(lines)

      assert.are.equal(1, #groups)
      assert.are.equal(3, #groups[1].items)
    end)

    it("handles multiple indented code blocks between items", function()
      local lines = {
        "1. First",
        "",
        "    ```",
        "    block 1",
        "    ```",
        "",
        "    ```",
        "    block 2",
        "    ```",
        "",
        "2. Second",
      }
      local groups = list.find_list_groups(lines)

      assert.are.equal(1, #groups)
      assert.are.equal(2, #groups[1].items)
    end)

    it("ignores list-like content inside code blocks", function()
      local lines = {
        "1. First",
        "    ```",
        "    3. fake item",
        "    ```",
        "2. Second",
      }
      local groups = list.find_list_groups(lines)

      assert.are.equal(1, #groups)
      assert.are.equal(2, #groups[1].items)
      assert.are.equal(1, groups[1].items[1].line_num)
      assert.are.equal(5, groups[1].items[2].line_num)
    end)

    it("handles code block after last item", function()
      local lines = {
        "1. First",
        "2. Second",
        "    ```",
        "    code",
        "    ```",
      }
      local groups = list.find_list_groups(lines)

      assert.are.equal(1, #groups)
      assert.are.equal(2, #groups[1].items)
    end)

    it("handles nested list with indented code block", function()
      local lines = {
        "1. Outer first",
        "    1. Inner first",
        "    ```",
        "    code",
        "    ```",
        "    2. Inner second",
        "2. Outer second",
      }
      local groups = list.find_list_groups(lines)

      -- Should have 2 groups: outer (2 items) and inner (2 items)
      assert.are.equal(2, #groups)
      assert.are.equal(2, #groups[1].items) -- Outer: lines 1, 7
      assert.are.equal(2, #groups[2].items) -- Inner: lines 2, 6
    end)
  end)

  describe("renumber_list_group", function()
    it("renumbers simple ordered list correctly", function()
      local group = {
        indent = 0,
        list_type = "ordered",
        items = {
          { line_num = 1, indent = "", checkbox = nil, content = "First", original_line = "3. First" },
          { line_num = 2, indent = "", checkbox = nil, content = "Second", original_line = "7. Second" },
          { line_num = 3, indent = "", checkbox = nil, content = "Third", original_line = "1. Third" },
        },
      }

      local changes = list.renumber_list_group(group)
      assert.is_not_nil(changes)
      assert.are.equal(3, #changes)
      assert.are.equal("1. First", changes[1].new_line)
      assert.are.equal("2. Second", changes[2].new_line)
      assert.are.equal("3. Third", changes[3].new_line)
    end)

    it("renumbers letter lists correctly", function()
      local group = {
        indent = 4,
        list_type = "letter_lower",
        items = {
          { line_num = 1, indent = "    ", checkbox = nil, content = "First", original_line = "    c. First" },
          { line_num = 2, indent = "    ", checkbox = nil, content = "Second", original_line = "    d. Second" },
        },
      }

      local changes = list.renumber_list_group(group)
      assert.is_not_nil(changes)
      assert.are.equal(2, #changes)
      assert.are.equal("    a. First", changes[1].new_line)
      assert.are.equal("    b. Second", changes[2].new_line)
    end)

    it("preserves checkboxes when renumbering", function()
      local group = {
        indent = 0,
        list_type = "ordered",
        items = {
          { line_num = 1, indent = "", checkbox = "x", content = "Done", original_line = "3. [x] Done" },
          { line_num = 2, indent = "", checkbox = " ", content = "Todo", original_line = "7. [ ] Todo" },
        },
      }

      local changes = list.renumber_list_group(group)
      assert.is_not_nil(changes)
      assert.are.equal(2, #changes)
      assert.are.equal("1. [x] Done", changes[1].new_line)
      assert.are.equal("2. [ ] Todo", changes[2].new_line)
    end)
  end)

  describe("renumber_ordered_lists integration", function()
    it("renumbers nested ordered lists correctly", function()
      local lines = {
        "1. A",
        "    1. B",
        "    2. C",
        "2. D",
        "    3. E",
        "    4. F",
        "3. G",
      }

      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("1. A", result[1])
      assert.are.equal("    1. B", result[2])
      assert.are.equal("    2. C", result[3])
      assert.are.equal("2. D", result[4])
      assert.are.equal("    1. E", result[5]) -- Should restart at 1
      assert.are.equal("    2. F", result[6]) -- Should be 2
      assert.are.equal("3. G", result[7])
    end)

    it("renumbers nested letter lists correctly", function()
      local lines = {
        "a. First",
        "    c. Nested 1",
        "    d. Nested 2",
        "b. Second",
        "    e. Nested 3",
        "    f. Nested 4",
      }

      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("a. First", result[1])
      assert.are.equal("    a. Nested 1", result[2])
      assert.are.equal("    b. Nested 2", result[3])
      assert.are.equal("b. Second", result[4])
      assert.are.equal("    a. Nested 3", result[5]) -- Should restart at a
      assert.are.equal("    b. Nested 4", result[6]) -- Should be b
    end)

    it("handles three-level nesting", function()
      local lines = {
        "1. Level 1",
        "    5. Level 2",
        "        7. Level 3",
        "        8. Level 3",
        "    6. Level 2",
        "2. Level 1",
      }

      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("1. Level 1", result[1])
      assert.are.equal("    1. Level 2", result[2])
      assert.are.equal("        1. Level 3", result[3])
      assert.are.equal("        2. Level 3", result[4])
      assert.are.equal("    2. Level 2", result[5])
      assert.are.equal("2. Level 1", result[6])
    end)

    it("separates lists with blank lines and renumbers each from 1", function()
      local lines = {
        "1. A",
        "2. B",
        "",
        "3. C",
        "4. D",
      }

      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("1. A", result[1])
      assert.are.equal("2. B", result[2])
      assert.are.equal("", result[3])
      assert.are.equal("1. C", result[4]) -- Should restart at 1
      assert.are.equal("2. D", result[5])
    end)

    it("handles letter lists separated by blank lines", function()
      local lines = {
        "a. First",
        "b. Second",
        "",
        "c. Third",
      }

      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("a. First", result[1])
      assert.are.equal("b. Second", result[2])
      assert.are.equal("", result[3])
      assert.are.equal("a. Third", result[4]) -- Should restart at a
    end)

    it("separates and renumbers ordered lists interrupted by unordered items", function()
      local lines = {
        "1. First",
        "- Bullet item",
        "3. Third",
        "4. Fourth",
      }

      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("1. First", result[1])
      assert.are.equal("- Bullet item", result[2]) -- Unordered unchanged
      assert.are.equal("1. Third", result[3]) -- Should restart at 1
      assert.are.equal("2. Fourth", result[4]) -- Should be 2
    end)

    it("renumbers correctly when nested unordered list is present", function()
      local lines = {
        "1. Hello",
        "  - Hi",
        "1. Hola",
      }

      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("1. Hello", result[1])
      assert.are.equal("  - Hi", result[2]) -- Nested unordered unchanged
      assert.are.equal("2. Hola", result[3]) -- Should be 2 (same group as Hello)
    end)

    it("does not renumber when continuation line is added (Alt-Enter)", function()
      local lines = {
        "1. Hello",
        "   ",
        "2. Hi",
        "3. Hola",
      }

      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("1. Hello", result[1])
      assert.are.equal("   ", result[2]) -- Continuation line
      assert.are.equal("2. Hi", result[3]) -- Should remain as 2, not restart at 1
      assert.are.equal("3. Hola", result[4]) -- Should remain as 3
    end)

    it("preserves numbering with continuation line with content", function()
      local lines = {
        "1. First item",
        "   continuation text",
        "2. Second item",
        "3. Third item",
      }

      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("1. First item", result[1])
      assert.are.equal("   continuation text", result[2])
      assert.are.equal("2. Second item", result[3]) -- Should remain as 2
      assert.are.equal("3. Third item", result[4]) -- Should remain as 3
    end)

    it("handles multiple continuation lines", function()
      local lines = {
        "1. First",
        "   line 1",
        "   line 2",
        "2. Second",
        "3. Third",
      }

      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("1. First", result[1])
      assert.are.equal("   line 1", result[2])
      assert.are.equal("   line 2", result[3])
      assert.are.equal("2. Second", result[4]) -- Should remain as 2
      assert.are.equal("3. Third", result[5]) -- Should remain as 3
    end)

    it("handles checkbox list with continuation lines", function()
      local lines = {
        "1. [ ] Task 1",
        "       details here",
        "2. [ ] Task 2",
        "3. [x] Task 3",
      }

      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("1. [ ] Task 1", result[1])
      assert.are.equal("       details here", result[2])
      assert.are.equal("2. [ ] Task 2", result[3]) -- Should remain as 2
      assert.are.equal("3. [x] Task 3", result[4]) -- Should remain as 3
    end)

    it("treats empty list items without trailing space as group-breaking", function()
      -- Fix for issue #282: bare markers like "3." (no trailing space)
      -- should NOT be recognized as list items in group scanning,
      -- preventing false renumbering when typing "E." or "I." at SOL
      local lines = {
        "1. A",
        "2. b",
        "3.",
        "4. c",
        "5.",
      }

      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      -- "3." and "5." break groups, so we get 3 separate groups:
      -- Group 1: items 1-2, Group 2: item 4 (renumbered to 1)
      -- "3." and "5." are unchanged (not recognized as list items)
      assert.are.equal("1. A", result[1])
      assert.are.equal("2. b", result[2])
      assert.are.equal("3.", result[3]) -- Unchanged, not a list item
      assert.are.equal("1. c", result[4]) -- Renumbered: new group starts at 1
      assert.are.equal("5.", result[5]) -- Unchanged, not a list item
    end)

    it("does not reset numbering across indented fenced code block", function()
      local lines = {
        "1. First",
        "2. Second",
        "",
        "    ```bash",
        "    echo hello",
        "    ```",
        "",
        "3. Third",
      }

      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("1. First", result[1])
      assert.are.equal("2. Second", result[2])
      assert.are.equal("3. Third", result[8]) -- Should stay 3, not reset to 1
    end)

    it("renumbers misnumbered items across indented fenced code block", function()
      local lines = {
        "1. First",
        "3. Second",
        "",
        "    ```bash",
        "    echo hello",
        "    ```",
        "",
        "5. Third",
      }

      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("1. First", result[1])
      assert.are.equal("2. Second", result[2]) -- Was 3, renumbered to 2
      assert.are.equal("3. Third", result[8]) -- Was 5, renumbered to 3
    end)

    it("resets numbering for non-indented fenced code block", function()
      local lines = {
        "1. First",
        "2. Second",
        "",
        "```",
        "code here",
        "```",
        "",
        "3. Third",
      }

      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("1. First", result[1])
      assert.are.equal("2. Second", result[2])
      assert.are.equal("1. Third", result[8]) -- Non-indented block breaks list; restart at 1
    end)

    it("resets numbering for non-indented fenced code block without blank lines", function()
      local lines = {
        "1. First",
        "2. Second",
        "```",
        "code here",
        "```",
        "3. Third",
      }

      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("1. First", result[1])
      assert.are.equal("2. Second", result[2])
      assert.are.equal("1. Third", result[6]) -- Non-indented block breaks list even without blank lines
    end)
  end)

  describe("checkbox management", function()
    describe("add_checkbox_to_line", function()
      it("adds checkbox to unordered list item", function()
        local line = "- Item without checkbox"
        local list_info = parse_line(line)
        local result = list.add_checkbox_to_line(line, list_info)
        assert.are.equal("- [ ] Item without checkbox", result)
      end)

      it("adds checkbox to ordered list item", function()
        local line = "1. First item"
        local list_info = parse_line(line)
        local result = list.add_checkbox_to_line(line, list_info)
        assert.are.equal("1. [ ] First item", result)
      end)

      it("adds checkbox to letter list item (lowercase)", function()
        local line = "a. Letter item"
        local list_info = parse_line(line)
        local result = list.add_checkbox_to_line(line, list_info)
        assert.are.equal("a. [ ] Letter item", result)
      end)

      it("adds checkbox to letter list item (uppercase)", function()
        local line = "A. Letter item"
        local list_info = parse_line(line)
        local result = list.add_checkbox_to_line(line, list_info)
        assert.are.equal("A. [ ] Letter item", result)
      end)

      it("adds checkbox to parenthesized ordered list", function()
        local line = "1) Parenthesized item"
        local list_info = parse_line(line)
        local result = list.add_checkbox_to_line(line, list_info)
        assert.are.equal("1) [ ] Parenthesized item", result)
      end)

      it("adds checkbox to parenthesized letter list (lowercase)", function()
        local line = "a) Parenthesized letter"
        local list_info = parse_line(line)
        local result = list.add_checkbox_to_line(line, list_info)
        assert.are.equal("a) [ ] Parenthesized letter", result)
      end)

      it("adds checkbox to parenthesized letter list (uppercase)", function()
        local line = "A) Parenthesized letter"
        local list_info = parse_line(line)
        local result = list.add_checkbox_to_line(line, list_info)
        assert.are.equal("A) [ ] Parenthesized letter", result)
      end)

      it("adds checkbox to indented list item", function()
        local line = "  - Indented item"
        local list_info = parse_line(line)
        local result = list.add_checkbox_to_line(line, list_info)
        assert.are.equal("  - [ ] Indented item", result)
      end)

      it("adds checkbox to list item with + marker", function()
        local line = "+ Plus marker item"
        local list_info = parse_line(line)
        local result = list.add_checkbox_to_line(line, list_info)
        assert.are.equal("+ [ ] Plus marker item", result)
      end)

      it("adds checkbox to list item with * marker", function()
        local line = "* Star marker item"
        local list_info = parse_line(line)
        local result = list.add_checkbox_to_line(line, list_info)
        assert.are.equal("* [ ] Star marker item", result)
      end)
    end)

    describe("replace_checkbox_state", function()
      it("toggles unchecked to checked", function()
        local line = "- [ ] Unchecked item"
        local list_info = parse_line(line)
        local result = list.replace_checkbox_state(line, list_info)
        assert.are.equal("- [x] Unchecked item", result)
      end)

      it("toggles checked to unchecked", function()
        local line = "- [x] Checked item"
        local list_info = parse_line(line)
        local result = list.replace_checkbox_state(line, list_info)
        assert.are.equal("- [ ] Checked item", result)
      end)

      it("toggles uppercase X to unchecked", function()
        local line = "- [X] Checked with uppercase"
        local list_info = parse_line(line)
        local result = list.replace_checkbox_state(line, list_info)
        assert.are.equal("- [ ] Checked with uppercase", result)
      end)

      it("toggles ordered list checkbox", function()
        local line = "1. [ ] Ordered unchecked"
        local list_info = parse_line(line)
        local result = list.replace_checkbox_state(line, list_info)
        assert.are.equal("1. [x] Ordered unchecked", result)
      end)

      it("toggles letter list checkbox", function()
        local line = "a. [x] Letter checked"
        local list_info = parse_line(line)
        local result = list.replace_checkbox_state(line, list_info)
        assert.are.equal("a. [ ] Letter checked", result)
      end)

      it("toggles indented checkbox", function()
        local line = "  - [x] Indented checked"
        local list_info = parse_line(line)
        local result = list.replace_checkbox_state(line, list_info)
        assert.are.equal("  - [ ] Indented checked", result)
      end)
    end)

    describe("toggle_checkbox_in_line", function()
      it("adds checkbox when none exists", function()
        local line = "- Regular item"
        local list_info = parse_line(line)
        local result = list.toggle_checkbox_in_line(line, list_info)
        assert.are.equal("- [ ] Regular item", result)
      end)

      it("toggles unchecked to checked", function()
        local line = "- [ ] Todo item"
        local list_info = parse_line(line)
        local result = list.toggle_checkbox_in_line(line, list_info)
        assert.are.equal("- [x] Todo item", result)
      end)

      it("toggles checked to unchecked", function()
        local line = "- [x] Completed item"
        local list_info = parse_line(line)
        local result = list.toggle_checkbox_in_line(line, list_info)
        assert.are.equal("- [ ] Completed item", result)
      end)

      it("works with ordered lists", function()
        local line = "1. Regular ordered"
        local list_info = parse_line(line)
        local result = list.toggle_checkbox_in_line(line, list_info)
        assert.are.equal("1. [ ] Regular ordered", result)
      end)

      it("works with letter lists", function()
        local line = "a. Letter item"
        local list_info = parse_line(line)
        local result = list.toggle_checkbox_in_line(line, list_info)
        assert.are.equal("a. [ ] Letter item", result)
      end)
    end)

    describe("toggle_checkbox_on_line", function()
      it("adds checkbox to list item without one", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- Item without checkbox" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- [ ] Item without checkbox", lines[1])
      end)

      it("toggles checkbox from unchecked to checked", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ] Unchecked item" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- [x] Unchecked item", lines[1])
      end)

      it("toggles checkbox from checked to unchecked", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [x] Checked item" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- [ ] Checked item", lines[1])
      end)

      it("does nothing on non-list lines", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "Regular paragraph text" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("Regular paragraph text", lines[1])
      end)

      it("does nothing on empty lines", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("", lines[1])
      end)

      it("works with ordered lists", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "1. First item" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("1. [ ] First item", lines[1])
      end)

      it("works with indented lists", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "  - Indented item" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("  - [ ] Indented item", lines[1])
      end)
    end)

    -- Regression: an empty task whose closing bracket ends the line parsed as a plain list
    -- item with content "[ ]", so toggling *added* a second checkbox and silently corrupted
    -- the line ("- [ ]" -> "- [ ] [ ]"). See issue #387. Assertions compare the whole line:
    -- a "contains [x]" check would have passed on the corrupted output.
    describe("empty checkbox at EOL (#387 regression)", function()
      ---Toggle line 1 of a single-line buffer and return the resulting line
      ---@param line string
      ---@return string
      local function toggle_line(line)
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { line })
        list.toggle_checkbox_on_line(1)
        return vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1]
      end

      ---@type { input: string, expected: string }[]
      local CASES = {
        { input = "- []", expected = "- [x] " },
        { input = "* []", expected = "* [x] " },
        { input = "1. []", expected = "1. [x] " },
        { input = "a. []", expected = "a. [x] " },
        { input = "  - []", expected = "  - [x] " },
        { input = "\t- []", expected = "\t- [x] " },
        { input = "- []   ", expected = "- [x] " },
        { input = "- [ ]", expected = "- [x] " },
        { input = "- [x]", expected = "- [ ] " },
        { input = "- [X]", expected = "- [ ] " },
        { input = "* [ ]", expected = "* [x] " },
        { input = "+ [x]", expected = "+ [ ] " },
        { input = "1. [ ]", expected = "1. [x] " },
        { input = "2. [x]", expected = "2. [ ] " },
        { input = "1) [ ]", expected = "1) [x] " },
        { input = "a. [ ]", expected = "a. [x] " },
        { input = "A. [x]", expected = "A. [ ] " },
        { input = "b) [ ]", expected = "b) [x] " },
        -- Custom/extended states are anything but x/X, so they toggle to checked
        { input = "- [-]", expected = "- [x] " },
        { input = "- [~]", expected = "- [x] " },
        { input = "  - [ ]", expected = "  - [x] " },
        { input = "\t- [x]", expected = "\t- [ ] " },
      }

      for _, case in ipairs(CASES) do
        it(("toggles %q in place without duplicating the bracket"):format(case.input), function()
          assert.are.equal(case.expected, toggle_line(case.input))
        end)
      end

      it("round-trips back to unchecked", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ]" })
        list.toggle_checkbox_on_line(1)
        list.toggle_checkbox_on_line(1)
        -- The marker→content pad is re-emitted, so the line keeps a single trailing space;
        -- the checkbox itself round-trips and is never duplicated.
        assert.are.same({ "- [ ] " }, vim.api.nvim_buf_get_lines(buf, 0, -1, false))
      end)

      it("round-trips an initially empty checkbox state", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- []" })
        list.toggle_checkbox_on_line(1)
        list.toggle_checkbox_on_line(1)
        assert.are.same({ "- [ ] " }, vim.api.nvim_buf_get_lines(buf, 0, -1, false))
      end)

      it("toggles via toggle_checkbox_line (normal mode entry point)", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ]" })
        vim.api.nvim_win_set_cursor(0, { 1, 0 })
        list.toggle_checkbox_line()
        assert.are.same({ "- [x] " }, vim.api.nvim_buf_get_lines(buf, 0, -1, false))
      end)

      it("toggles via toggle_checkbox_insert (insert mode entry point)", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ]" })
        vim.api.nvim_win_set_cursor(0, { 1, 4 })
        list.toggle_checkbox_insert()
        assert.are.same({ "- [x] " }, vim.api.nvim_buf_get_lines(buf, 0, -1, false))
      end)

      it("toggles a range mixing empty and content checkboxes", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
          "- [ ]",
          "- [ ] has content",
          "- [x]",
          "1. [ ]",
        })
        vim.cmd("normal! ggVGG")
        list.toggle_checkbox_range()
        assert.are.same({
          "- [x] ",
          "- [x] has content",
          "- [ ] ",
          "1. [x] ",
        }, vim.api.nvim_buf_get_lines(buf, 0, -1, false))
      end)

      it("leaves an unterminated bracket alone (adds a checkbox, does not invent a state)", function()
        assert.are.equal("- [ ] [not a checkbox", toggle_line("- [not a checkbox"))
      end)
    end)

    describe("toggle_checkbox_range", function()
      it("adds checkboxes to multiple list items", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
          "- First item",
          "- Second item",
          "- Third item",
        })
        -- Enter visual mode and select lines 1-2
        vim.cmd("normal! ggV")
        vim.cmd("normal! j")
        list.toggle_checkbox_range()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- [ ] First item", lines[1])
        assert.are.equal("- [ ] Second item", lines[2])
        assert.are.equal("- Third item", lines[3])
      end)

      it("toggles checkboxes in multiple list items", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
          "- [ ] Unchecked",
          "- [x] Checked",
          "- Regular",
        })
        -- Enter visual mode and select all 3 lines
        vim.cmd("normal! ggV")
        vim.cmd("normal! 2j")
        list.toggle_checkbox_range()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- [x] Unchecked", lines[1])
        assert.are.equal("- [ ] Checked", lines[2])
        assert.are.equal("- [ ] Regular", lines[3])
      end)
    end)

    describe("toggle_checkbox_line (normal mode)", function()
      it("toggles checkbox on current line", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ] Todo" })
        vim.api.nvim_win_set_cursor(0, { 1, 0 })
        list.toggle_checkbox_line()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- [x] Todo", lines[1])
      end)
    end)

    describe("toggle_checkbox_insert (insert mode)", function()
      it("toggles checkbox and maintains cursor position", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ] Todo item" })
        vim.api.nvim_win_set_cursor(0, { 1, 10 })
        local initial_col = vim.api.nvim_win_get_cursor(0)[2]
        list.toggle_checkbox_insert()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        local final_col = vim.api.nvim_win_get_cursor(0)[2]
        assert.are.equal("- [x] Todo item", lines[1])
        assert.are.equal(initial_col, final_col)
      end)
    end)
  end)

  describe("content splitting and continuation", function()
    describe("handle_enter with content splitting", function()
      it("splits content at cursor position in unordered list", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- This is some content" })
        vim.api.nvim_win_set_cursor(0, { 1, 14 }) -- After "some"
        list.handle_enter()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- This is some", lines[1])
        assert.are.equal("- content", lines[2])
      end)

      it("splits content at cursor position in ordered list", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "1. First item content" })
        vim.api.nvim_win_set_cursor(0, { 1, 13 }) -- After "item"
        list.handle_enter()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("1. First item", lines[1])
        assert.are.equal("2. content", lines[2])
      end)

      it("splits content at cursor position in checkbox list", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ] Task with details" })
        vim.api.nvim_win_set_cursor(0, { 1, 15 }) -- After "with"
        list.handle_enter()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- [ ] Task with", lines[1])
        assert.are.equal("- [ ] details", lines[2])
      end)

      it("splits content at cursor position in letter list", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "a. Alpha item here" })
        vim.api.nvim_win_set_cursor(0, { 1, 13 }) -- After "item"
        list.handle_enter()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("a. Alpha item", lines[1])
        assert.are.equal("b. here", lines[2])
      end)

      it("positions cursor at content start of new item after split", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- First half content" })
        vim.api.nvim_win_set_cursor(0, { 1, 11 }) -- After "half"
        list.handle_enter()
        local cursor = vim.api.nvim_win_get_cursor(0)
        assert.are.equal(2, cursor[1]) -- Second line
        assert.are.equal(2, cursor[2]) -- After "- "
      end)

      it("creates normal list item when cursor is near end of line", function()
        local line = "- Content"
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { line })
        -- Set cursor after all content
        -- Note: nvim_win_set_cursor clamps column #line to #line-1 (the last valid character position)
        -- At last char position, content will be split
        vim.api.nvim_win_set_cursor(0, { 1, #line })
        list.handle_enter()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        -- Cursor at last char splits: "- Conten" + "t" -> "- Conten" + "- t"
        assert.are.equal("- Conten", lines[1])
        assert.are.equal("- t", lines[2])
      end)
    end)

    describe("continue_list_content for content continuation", function()
      it("continues content on next line for unordered list", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- First line text" })
        vim.api.nvim_win_set_cursor(0, { 1, 12 }) -- After "line"
        list.continue_list_content()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- First line", lines[1])
        assert.are.equal("  text", lines[2])
      end)

      it("continues content on next line for ordered list", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "1. Item with more text" })
        vim.api.nvim_win_set_cursor(0, { 1, 12 }) -- After "with"
        list.continue_list_content()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("1. Item with", lines[1])
        assert.are.equal("   more text", lines[2])
      end)

      it("continues content on next line for checkbox list", function()
        local line = "- [ ] Task continues here"
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { line })
        local target = "- [ ] Task continues"
        vim.api.nvim_win_set_cursor(0, { 1, #target }) -- After "continues"
        list.continue_list_content()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- [ ] Task continues", lines[1])
        assert.are.equal("      here", lines[2])
      end)

      it("continues content on next line for letter list", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "a. Content to continue" })
        vim.api.nvim_win_set_cursor(0, { 1, 13 }) -- After "to"
        list.continue_list_content()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("a. Content to", lines[1])
        assert.are.equal("   continue", lines[2])
      end)

      it("positions cursor at correct indentation on continuation line", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- Some text" })
        vim.api.nvim_win_set_cursor(0, { 1, 6 }) -- After "Some"
        list.continue_list_content()
        local cursor = vim.api.nvim_win_get_cursor(0)
        assert.are.equal(2, cursor[1]) -- Second line
        assert.are.equal(2, cursor[2]) -- At indentation start (after "  ")
      end)

      -- Repeated `<A-CR>` leaves the cursor on a continuation line, which carries no marker.
      -- Matching only marker lines made every press after the first fall through to whatever
      -- else owns `<A-CR>`.
      it("continues again from a continuation line of an unordered item", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- First line", "  text more" })
        vim.api.nvim_win_set_cursor(0, { 2, 6 }) -- After "text"
        list.continue_list_content()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- First line", lines[1])
        assert.are.equal("  text", lines[2])
        assert.are.equal("  more", lines[3])
      end)

      it("continues again from a continuation line of an ordered item", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "1. First line", "   text more" })
        vim.api.nvim_win_set_cursor(0, { 2, 7 }) -- After "text"
        list.continue_list_content()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("1. First line", lines[1])
        assert.are.equal("   text", lines[2])
        assert.are.equal("   more", lines[3])
      end)

      it("keeps checkbox content alignment when continuing from a continuation line", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ] Task", "      note here" })
        vim.api.nvim_win_set_cursor(0, { 2, 10 }) -- After "note"
        list.continue_list_content()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("      note", lines[2])
        assert.are.equal("      here", lines[3])
      end)

      -- The decisive assertion for the repeated-<A-CR> bug. In a bare Neovim the raw-key
      -- fallback happens to produce the same text as the real handler, so comparing buffer
      -- contents hides the defect; it only surfaces once another plugin owns `<A-CR>`.
      -- Assert on the handoff itself instead.
      it("does not hand <A-CR> back to other plugins from a continuation line", function()
        local keymap_fallback = require("markdown-plus.keymap_fallback")
        local original_run = keymap_fallback.run
        local deferred = 0
        keymap_fallback.run = function()
          deferred = deferred + 1
        end

        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- First line", "  text more" })
        vim.api.nvim_win_set_cursor(0, { 2, 6 })
        list.continue_list_content()

        keymap_fallback.run = original_run
        assert.equals(0, deferred)
      end)

      it("still hands <A-CR> back on a plain non-list line", function()
        local keymap_fallback = require("markdown-plus.keymap_fallback")
        local original_run = keymap_fallback.run
        local deferred = 0
        keymap_fallback.run = function()
          deferred = deferred + 1
        end

        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "just a paragraph" })
        vim.api.nvim_win_set_cursor(0, { 1, 4 })
        list.continue_list_content()

        keymap_fallback.run = original_run
        assert.equals(1, deferred)
      end)

      -- Outside a list `<A-CR>` is not ours: it yields through `keymap_fallback` like every
      -- other default key, rather than hand-rolling a line split. Covered by the
      -- "keymap fallback" suite below, which drives a real keypress.
    end)

    describe("handle_enter with continuation lines", function()
      it("creates next list item when pressing Enter on continuation line", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- Hello", "  World" })
        vim.api.nvim_win_set_cursor(0, { 2, 7 }) -- After "World"
        list.handle_enter()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- Hello", lines[1])
        assert.are.equal("  World", lines[2])
        assert.are.equal("- ", lines[3])
      end)

      it("creates next list item for ordered list continuation", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "1. First item", "   continuation text" })
        vim.api.nvim_win_set_cursor(0, { 2, 20 }) -- After "text"
        list.handle_enter()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("1. First item", lines[1])
        assert.are.equal("   continuation text", lines[2])
        assert.are.equal("2. ", lines[3])
      end)

      it("creates next list item for checkbox list continuation", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ] Task", "      more details" })
        vim.api.nvim_win_set_cursor(0, { 2, 18 }) -- After "details"
        list.handle_enter()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- [ ] Task", lines[1])
        assert.are.equal("      more details", lines[2])
        assert.are.equal("- [ ] ", lines[3])
      end)

      it("splits continuation line content when cursor in middle", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- Item", "  continuation here" })
        vim.api.nvim_win_set_cursor(0, { 2, 14 }) -- After "continuation", before space
        list.handle_enter()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- Item", lines[1])
        assert.are.equal("  continuation", lines[2])
        assert.are.equal("- here", lines[3])
      end)
    end)
  end)

  describe("checkbox completion timestamps", function()
    local markdown_plus

    before_each(function()
      markdown_plus = require("markdown-plus")
      -- Reset to default config before each test
      markdown_plus.config.list = {
        checkbox_completion = {
          enabled = false,
          format = "emoji",
          date_format = "%Y-%m-%d",
          remove_on_uncheck = true,
          update_existing = true,
        },
      }
    end)

    describe("when disabled (default)", function()
      it("does not add timestamp when checking task", function()
        markdown_plus.config.list.checkbox_completion.enabled = false
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ] Task to complete" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- [x] Task to complete", lines[1])
      end)
    end)

    describe("when enabled with emoji format", function()
      before_each(function()
        markdown_plus.config.list.checkbox_completion.enabled = true
        markdown_plus.config.list.checkbox_completion.format = "emoji"
      end)

      it("adds emoji timestamp when checking task", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ] Task to complete" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        -- Should match pattern: "- [x] Task to complete ✅ YYYY-MM-DD"
        assert.is_not_nil(lines[1]:match("^%- %[x%] Task to complete ✅ %d%d%d%d%-%d%d%-%d%d$"))
      end)

      it("removes timestamp when unchecking task", function()
        markdown_plus.config.list.checkbox_completion.remove_on_uncheck = true
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [x] Task completed ✅ 2024-01-15" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- [ ] Task completed", lines[1])
      end)

      it("preserves timestamp when unchecking if remove_on_uncheck is false", function()
        markdown_plus.config.list.checkbox_completion.remove_on_uncheck = false
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [x] Task completed ✅ 2024-01-15" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- [ ] Task completed ✅ 2024-01-15", lines[1])
      end)

      it("updates existing timestamp when re-checking task", function()
        markdown_plus.config.list.checkbox_completion.update_existing = true
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ] Task completed ✅ 2024-01-15" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        -- Should have updated timestamp (today's date), not 2024-01-15
        local today = os.date("%Y-%m-%d")
        -- Escape hyphens in today's date for pattern matching
        local today_pattern = today:gsub("%-", "%%-")
        assert.is_not_nil(lines[1]:match("^%- %[x%] Task completed ✅ " .. today_pattern .. "$"))
      end)

      it("does not update existing timestamp when update_existing is false", function()
        markdown_plus.config.list.checkbox_completion.update_existing = false
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ] Task completed ✅ 2024-01-15" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        -- Should keep original timestamp
        assert.are.equal("- [x] Task completed ✅ 2024-01-15", lines[1])
      end)
    end)

    describe("when enabled with comment format", function()
      before_each(function()
        markdown_plus.config.list.checkbox_completion.enabled = true
        markdown_plus.config.list.checkbox_completion.format = "comment"
      end)

      it("adds comment timestamp when checking task", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ] Task to complete" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        -- Should match pattern: "- [x] Task to complete <!-- completed: YYYY-MM-DD -->"
        assert.is_not_nil(lines[1]:match("^%- %[x%] Task to complete <!%-%- completed: %d%d%d%d%-%d%d%-%d%d %-%->$"))
      end)

      it("removes comment timestamp when unchecking task", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [x] Task completed <!-- completed: 2024-01-15 -->" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- [ ] Task completed", lines[1])
      end)
    end)

    describe("when enabled with dataview format", function()
      before_each(function()
        markdown_plus.config.list.checkbox_completion.enabled = true
        markdown_plus.config.list.checkbox_completion.format = "dataview"
      end)

      it("adds dataview timestamp when checking task", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ] Task to complete" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        -- Should match pattern: "- [x] Task to complete [completion:: YYYY-MM-DD]"
        assert.is_not_nil(lines[1]:match("^%- %[x%] Task to complete %[completion:: %d%d%d%d%-%d%d%-%d%d%]$"))
      end)

      it("removes dataview timestamp when unchecking task", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [x] Task completed [completion:: 2024-01-15]" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- [ ] Task completed", lines[1])
      end)
    end)

    describe("when enabled with parenthetical format", function()
      before_each(function()
        markdown_plus.config.list.checkbox_completion.enabled = true
        markdown_plus.config.list.checkbox_completion.format = "parenthetical"
      end)

      it("adds parenthetical timestamp when checking task", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ] Task to complete" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        -- Should match pattern: "- [x] Task to complete (completed: YYYY-MM-DD)"
        assert.is_not_nil(lines[1]:match("^%- %[x%] Task to complete %(completed: %d%d%d%d%-%d%d%-%d%d%)$"))
      end)

      it("removes parenthetical timestamp when unchecking task", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [x] Task completed (completed: 2024-01-15)" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- [ ] Task completed", lines[1])
      end)
    end)

    describe("custom date format", function()
      before_each(function()
        markdown_plus.config.list.checkbox_completion.enabled = true
        markdown_plus.config.list.checkbox_completion.format = "emoji"
      end)

      it("uses custom date format when specified", function()
        markdown_plus.config.list.checkbox_completion.date_format = "%d/%m/%Y"
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ] Task to complete" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        -- Should match pattern: "- [x] Task to complete ✅ DD/MM/YYYY"
        assert.is_not_nil(lines[1]:match("^%- %[x%] Task to complete ✅ %d%d/%d%d/%d%d%d%d$"))
      end)
    end)

    describe("ordered list checkboxes", function()
      before_each(function()
        markdown_plus.config.list.checkbox_completion.enabled = true
        markdown_plus.config.list.checkbox_completion.format = "emoji"
      end)

      it("adds timestamp to ordered list checkbox", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "1. [ ] Ordered task" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.is_not_nil(lines[1]:match("^1%. %[x%] Ordered task ✅ %d%d%d%d%-%d%d%-%d%d$"))
      end)
    end)

    describe("indented list checkboxes", function()
      before_each(function()
        markdown_plus.config.list.checkbox_completion.enabled = true
        markdown_plus.config.list.checkbox_completion.format = "emoji"
      end)

      it("adds timestamp to indented checkbox", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "  - [ ] Nested task" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.is_not_nil(lines[1]:match("^  %- %[x%] Nested task ✅ %d%d%d%d%-%d%d%-%d%d$"))
      end)
    end)

    describe("toggle_checkbox_range with completion", function()
      before_each(function()
        markdown_plus.config.list.checkbox_completion.enabled = true
        markdown_plus.config.list.checkbox_completion.format = "emoji"
      end)

      it("adds timestamps to multiple tasks when checking", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
          "- [ ] First task",
          "- [ ] Second task",
          "- [ ] Third task",
        })
        -- Enter visual mode and select all 3 lines
        vim.cmd("normal! ggV")
        vim.cmd("normal! 2j")
        list.toggle_checkbox_range()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.is_not_nil(lines[1]:match("^%- %[x%] First task ✅ %d%d%d%d%-%d%d%-%d%d$"))
        assert.is_not_nil(lines[2]:match("^%- %[x%] Second task ✅ %d%d%d%d%-%d%d%-%d%d$"))
        assert.is_not_nil(lines[3]:match("^%- %[x%] Third task ✅ %d%d%d%d%-%d%d%-%d%d$"))
      end)
    end)

    describe("edge cases: content with numbers and punctuation", function()
      before_each(function()
        markdown_plus.config.list.checkbox_completion.enabled = true
        markdown_plus.config.list.checkbox_completion.format = "emoji"
        markdown_plus.config.list.checkbox_completion.remove_on_uncheck = true
      end)

      it("does not remove phone number when unchecking task", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [x] Call 555-1234 ✅ 2024-01-15" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        -- Should only remove the timestamp, not the phone number
        assert.are.equal("- [ ] Call 555-1234", lines[1])
      end)

      it("does not remove price when unchecking task", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [x] Buy item for $19.99 ✅ 2024-01-15" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        -- Should only remove the timestamp, not the price
        assert.are.equal("- [ ] Buy item for $19.99", lines[1])
      end)

      it("does not remove arbitrary numbers when unchecking task", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [x] Task 123.456 done ✅ 2024-01-15" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        -- Should only remove the timestamp, not the numbers
        assert.are.equal("- [ ] Task 123.456 done", lines[1])
      end)

      it("correctly handles task with date-like content and timestamp", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [x] Meeting on 2024-12-25 ✅ 2024-01-15" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        -- Should only remove the timestamp at the end, not the date in content
        assert.are.equal("- [ ] Meeting on 2024-12-25", lines[1])
      end)

      it("handles trailing whitespace before timestamp correctly", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ] Task with spaces  " })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        -- Should trim trailing whitespace before adding timestamp
        assert.is_not_nil(lines[1]:match("^%- %[x%] Task with spaces ✅ %d%d%d%d%-%d%d%-%d%d$"))
        -- Ensure no extra spaces between content and timestamp
        assert.is_nil(lines[1]:match("  ✅"))
      end)

      it("trims trailing whitespace when unchecking task with timestamp", function()
        -- Task with trailing spaces before timestamp (simulating manual edit)
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [x] Task   ✅ 2024-01-15" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        -- Should remove both timestamp and trailing whitespace
        assert.are.equal("- [ ] Task", lines[1])
      end)

      it("handles invalid date format gracefully", function()
        markdown_plus.config.list.checkbox_completion.date_format = "%Q" -- Invalid format
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ] Task to complete" })
        list.toggle_checkbox_on_line(1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        -- Should not crash, even with invalid format (may result in literal format string or empty)
        -- Just verify the checkbox was toggled and a timestamp marker exists
        assert.is_true(lines[1]:match("^%- %[x%] Task to complete ✅") ~= nil)
      end)
    end)
  end)

  describe("unicode character handling", function()
    describe("handle_backspace with multi-byte characters", function()
      -- Outside list-marker context `handle_backspace` now defers to `keymap_fallback`,
      -- which queues keys rather than editing the buffer directly. These cases therefore
      -- drive a real insert-mode session through the buffer-local `<BS>` mapping so the
      -- queued keys are flushed; UTF-8 correctness is now Neovim's own backspace behavior.
      before_each(function()
        insert_mode.map_backspace_default(list.handle_backspace, buf)
      end)

      after_each(function()
        insert_mode.unmap_backspace_default(buf)
      end)

      it("deletes multi-byte CJK character (Chinese period) in non-list line", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "Test。item" })
        -- Position cursor after the Chinese period character (3 bytes: E3 80 82)
        local result = insert_mode.backspace(1, 7) -- After "Test。"
        assert.are.equal("Testitem", result.lines[1])
      end)

      it("deletes multi-byte CJK character in list content", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- Test。item" })
        local result = insert_mode.backspace(1, 9) -- After "- Test。"
        assert.are.equal("- Testitem", result.lines[1])
      end)

      it("deletes emoji (4-byte UTF-8) in non-list line", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "Test🎉item" })
        -- Position cursor after the emoji (4 bytes: F0 9F 8E 89)
        local result = insert_mode.backspace(1, 8) -- After "Test🎉"
        assert.are.equal("Testitem", result.lines[1])
      end)

      it("deletes emoji in list content", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- Test🎉item" })
        local result = insert_mode.backspace(1, 10) -- After "- Test🎉"
        assert.are.equal("- Testitem", result.lines[1])
      end)

      it("deletes multi-byte character in ordered list", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "1. Test。item" })
        local result = insert_mode.backspace(1, 10) -- After "1. Test。"
        assert.are.equal("1. Testitem", result.lines[1])
      end)

      it("deletes multi-byte character in checkbox list", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ] Test。item" })
        local result = insert_mode.backspace(1, 13) -- After "- [ ] Test。"
        assert.are.equal("- [ ] Testitem", result.lines[1])
      end)

      it("deletes accented character (2-byte UTF-8) in list", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- Caféx" })
        -- "- Caféx" = "- " (2) + "Caf" (3) + "é" (2) + "x" (1) = 8 bytes total
        local result = insert_mode.backspace(1, 7) -- After "- Café", before "x"
        assert.are.equal("- Cafx", result.lines[1])
        assert.are.equal(5, result.cursor[2]) -- After "- Caf"
      end)

      it("deletes multiple multi-byte characters sequentially", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- 你好世界x" })
        -- Each Chinese character is 3 bytes: "- " (2) + 4 chars * 3 bytes + "x" = 15 bytes
        local result = insert_mode.backspace(1, 14) -- Delete 界
        assert.are.equal("- 你好世x", result.lines[1])
        assert.are.equal(11, result.cursor[2]) -- After "- 你好世" (2 + 9)

        result = insert_mode.backspace(1, result.cursor[2]) -- Delete 世
        assert.are.equal("- 你好x", result.lines[1])
        assert.are.equal(8, result.cursor[2]) -- After "- 你好" (2 + 6)
      end)

      it("handles backspace at start of line with multi-byte characters", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "First", "Second" })
        local result = insert_mode.backspace(2, 0)
        assert.are.equal("FirstSecond", result.lines[1])
        assert.are.equal(1, #result.lines) -- Lines should be joined
        assert.are.equal(5, result.cursor[2]) -- After "First"
      end)

      it("does not delete before start of line", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "Test。" })
        local result = insert_mode.backspace(1, 0)
        assert.are.equal("Test。", result.lines[1]) -- Should remain unchanged
      end)

      it("positions cursor correctly after deleting multi-byte character", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- Test。item" })
        local result = insert_mode.backspace(1, 9) -- After "- Test。"
        assert.are.equal(1, result.cursor[1]) -- Same line
        assert.are.equal(6, result.cursor[2]) -- After "- Test" (before where 。 was)
      end)
    end)
  end)

  describe("skip_in_codeblock wrapper", function()
    local handlers = require("markdown-plus.list.handlers")

    it("does not call handler when inside code block", function()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
        "```rust",
        "- this looks like a list but is code",
        "```",
      })
      vim.api.nvim_win_set_cursor(0, { 2, 0 }) -- inside code block

      local handler_called = false
      local wrapped = handlers.skip_in_codeblock(function()
        handler_called = true
      end, "<Tab>")

      wrapped()

      assert.is_false(handler_called)
    end)

    it("calls handler when not inside code block", function()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
        "# Header",
        "- actual list item",
        "```",
        "code",
        "```",
      })
      vim.api.nvim_win_set_cursor(0, { 2, 0 }) -- on list item, not in code block

      local handler_called = false
      local wrapped = handlers.skip_in_codeblock(function()
        handler_called = true
      end, "<Tab>")

      wrapped()

      assert.is_true(handler_called)
    end)

    it("handles tilde code blocks", function()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
        "~~~python",
        "- comment that looks like list",
        "~~~",
      })
      vim.api.nvim_win_set_cursor(0, { 2, 0 })

      local handler_called = false
      local wrapped = handlers.skip_in_codeblock(function()
        handler_called = true
      end, "<Tab>")

      wrapped()

      assert.is_false(handler_called)
    end)

    it("works correctly after code block ends", function()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
        "```",
        "code",
        "```",
        "- real list item",
      })
      vim.api.nvim_win_set_cursor(0, { 4, 0 }) -- after code block

      local handler_called = false
      local wrapped = handlers.skip_in_codeblock(function()
        handler_called = true
      end, "<Tab>")

      wrapped()

      assert.is_true(handler_called)
    end)
  end)

  describe("keymap fallback for <CR>, <Tab>, <S-Tab> and code blocks", function()
    local handlers = require("markdown-plus.list.handlers")

    -- No typeahead-drain `after_each` is needed here: every case goes through
    -- `insert_mode.press`, which feeds with the "x" flag and therefore flushes the
    -- typeahead (including anything the fallback queued) before returning.

    -- Defaults installed here mirror `list/keymaps.lua`: a buffer-local key mapped to a
    -- `<Plug>` rhs whose handler is wrapped in `skip_in_codeblock`.
    local DEFAULTS = {
      { key = "<CR>", plug = "<Plug>(MarkdownPlusListEnter)", handler = "handle_enter" },
      { key = "<Tab>", plug = "<Plug>(MarkdownPlusListIndent)", handler = "handle_tab" },
      { key = "<S-Tab>", plug = "<Plug>(MarkdownPlusListOutdent)", handler = "handle_shift_tab" },
      { key = "<BS>", plug = "<Plug>(MarkdownPlusListBackspace)", handler = "handle_backspace" },
      { key = "<A-CR>", plug = "<Plug>(MarkdownPlusListShiftEnter)", handler = "continue_list_content" },
    }

    ---Counts of foreign-mapping invocations, keyed by lhs
    ---@type table<string, integer>
    local foreign_calls

    ---Install a foreign (non-markdown-plus) global insert-mode mapping for `lhs`
    ---@param lhs string
    ---@return nil
    local function map_foreign(lhs)
      vim.keymap.set("i", lhs, function()
        foreign_calls[lhs] = (foreign_calls[lhs] or 0) + 1
      end)
    end

    ---Number of times the foreign mapping for `lhs` fired
    ---@param lhs string
    ---@return integer
    local function calls(lhs)
      return foreign_calls[lhs] or 0
    end

    before_each(function()
      foreign_calls = {}
      for _, default in ipairs(DEFAULTS) do
        insert_mode.map_default(
          "i",
          default.key,
          default.plug,
          handlers.skip_in_codeblock(list[default.handler], default.key, "i"),
          buf
        )
        map_foreign(default.key)
      end
    end)

    after_each(function()
      for _, default in ipairs(DEFAULTS) do
        insert_mode.unmap_default("i", default.key, default.plug, buf)
        pcall(vim.keymap.del, "i", default.key)
      end
    end)

    describe("<CR>", function()
      it("runs the foreign mapping instead of splitting the line outside a list", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "Regular text" })
        local result = insert_mode.press("<CR>", 1, 7)
        assert.are.equal(1, calls("<CR>"))
        assert.are.same({ "Regular text" }, result.lines)
      end)

      it("continues the list and does not run the foreign mapping in list context", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- Item" })
        local result = insert_mode.press("<CR>", 1, 6)
        assert.are.equal(0, calls("<CR>"))
        assert.are.same({ "- Item", "- " }, result.lines)
      end)

      it("runs the foreign mapping inside a fenced code block", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "```lua", "code", "```" })
        local result = insert_mode.press("<CR>", 2, 2)
        assert.are.equal(1, calls("<CR>"))
        assert.are.same({ "```lua", "code", "```" }, result.lines)
      end)
    end)

    -- `<A-CR>` (continue list content) used to hand-roll a line split outside list context,
    -- which clobbered any terminal/multicursor plugin owning the key. It now defers like the
    -- rest of the default surface.
    describe("<A-CR>", function()
      it("runs the foreign mapping instead of splitting the line outside a list", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "Regular text here" })
        local result = insert_mode.press("<A-CR>", 1, 8)
        assert.are.equal(1, calls("<A-CR>"))
        assert.are.same({ "Regular text here" }, result.lines)
      end)

      it("continues list content and does not run the foreign mapping in list context", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- First line text" })
        local result = insert_mode.press("<A-CR>", 1, 12)
        assert.are.equal(0, calls("<A-CR>"))
        assert.are.same({ "- First line", "  text" }, result.lines)
      end)

      it("runs the foreign mapping inside a fenced code block", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "```lua", "code", "```" })
        local result = insert_mode.press("<A-CR>", 2, 2)
        assert.are.equal(1, calls("<A-CR>"))
        assert.are.same({ "```lua", "code", "```" }, result.lines)
      end)

      -- With nothing to defer to, the fallback degrades to the raw key. Vanilla Neovim ignores
      -- the Alt modifier on `<CR>` and splits the line, so the visible result matches the
      -- hand-rolled split this replaced — but it now comes from Neovim, honouring 'autoindent',
      -- 'formatoptions' and abbreviations, which the hand-roll silently dropped.
      it("degrades to native behavior when no foreign mapping exists", function()
        pcall(vim.keymap.del, "i", "<A-CR>")
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "Regular text here" })
        local result = insert_mode.press("<A-CR>", 1, 8)
        assert.are.same({ "Regular ", "text here" }, result.lines)
      end)

      -- The hand-rolled split ignored 'autoindent'; the native path restores it.
      it("preserves 'autoindent' on the native fallback", function()
        pcall(vim.keymap.del, "i", "<A-CR>")
        local saved_autoindent = vim.bo[buf].autoindent
        vim.bo[buf].autoindent = true
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "    indented text" })

        local result = insert_mode.press("<A-CR>", 1, 12)
        vim.bo[buf].autoindent = saved_autoindent

        assert.are.same({ "    indented", "    text" }, result.lines)
      end)
    end)

    describe("<Tab>", function()
      it("runs the foreign mapping instead of inserting a tab outside a list", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "Regular text" })
        local result = insert_mode.press("<Tab>", 1, 4)
        assert.are.equal(1, calls("<Tab>"))
        assert.are.same({ "Regular text" }, result.lines)
      end)

      it("indents and does not run the foreign mapping in list context", function()
        vim.bo[buf].shiftwidth = 2
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- Item" })
        local result = insert_mode.press("<Tab>", 1, 2)
        assert.are.equal(0, calls("<Tab>"))
        assert.are.same({ "  - Item" }, result.lines)
      end)

      it("runs the foreign mapping inside a fenced code block", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "```lua", "code", "```" })
        local result = insert_mode.press("<Tab>", 2, 2)
        assert.are.equal(1, calls("<Tab>"))
        assert.are.same({ "```lua", "code", "```" }, result.lines)
      end)
    end)

    describe("<S-Tab>", function()
      it("runs the foreign mapping outside a list", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "Regular text" })
        local result = insert_mode.press("<S-Tab>", 1, 4)
        assert.are.equal(1, calls("<S-Tab>"))
        assert.are.same({ "Regular text" }, result.lines)
      end)

      it("outdents and does not run the foreign mapping in list context", function()
        vim.bo[buf].shiftwidth = 2
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "  - Item" })
        local result = insert_mode.press("<S-Tab>", 1, 4)
        assert.are.equal(0, calls("<S-Tab>"))
        assert.are.same({ "- Item" }, result.lines)
      end)
    end)

    describe("<BS>", function()
      it("runs the foreign mapping inside a fenced code block", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "```lua", "code", "```" })
        local result = insert_mode.press("<BS>", 2, 4)
        assert.are.equal(1, calls("<BS>"))
        assert.are.same({ "```lua", "code", "```" }, result.lines)
      end)
    end)

    -- `skip_in_codeblock` is shared by insert-mode keys and the normal-mode `o`/`O`
    -- defaults, so the mode it resolves the fallback in must follow the mapping, not the
    -- key. These cases invoke the wrapper directly: the mode argument is what is under
    -- test, not the keypress plumbing.
    describe("mode parameter", function()
      ---Counts of foreign-mapping invocations, keyed by "<mode>:<lhs>"
      ---@type table<string, integer>
      local mode_calls

      ---Install a foreign global mapping for `lhs` in `mode`
      ---@param mode string
      ---@param lhs string
      ---@return nil
      local function map_foreign_in(mode, lhs)
        vim.keymap.set(mode, lhs, function()
          local key = mode .. ":" .. lhs
          mode_calls[key] = (mode_calls[key] or 0) + 1
        end)
      end

      ---Number of times the foreign mapping for `mode`/`lhs` fired
      ---@param mode string
      ---@param lhs string
      ---@return integer
      local function calls_in(mode, lhs)
        return mode_calls[mode .. ":" .. lhs] or 0
      end

      before_each(function()
        mode_calls = {}
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "```lua", "code", "```" })
        vim.api.nvim_win_set_cursor(0, { 2, 0 }) -- inside the code block
      end)

      after_each(function()
        -- When no target resolves, the wrapper queues the raw key; execute the typeahead
        -- and leave insert mode so nothing leaks into a later spec.
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "x", false)
        for _, mode in ipairs({ "n", "i" }) do
          pcall(vim.keymap.del, mode, "o")
          pcall(vim.keymap.del, mode, "O")
        end
      end)

      it("resolves o against normal-mode mappings", function()
        map_foreign_in("n", "o")
        handlers.skip_in_codeblock(list.handle_normal_o, "o", "n")()
        assert.are.equal(1, calls_in("n", "o"))
      end)

      it("does not resolve o against insert-mode mappings", function()
        map_foreign_in("i", "o")
        handlers.skip_in_codeblock(list.handle_normal_o, "o", "n")()
        assert.are.equal(0, calls_in("i", "o"))
      end)

      it("resolves O against normal-mode mappings", function()
        map_foreign_in("n", "O")
        handlers.skip_in_codeblock(list.handle_normal_O, "O", "n")()
        assert.are.equal(1, calls_in("n", "O"))
      end)

      it("does not resolve O against insert-mode mappings", function()
        map_foreign_in("i", "O")
        handlers.skip_in_codeblock(list.handle_normal_O, "O", "n")()
        assert.are.equal(0, calls_in("i", "O"))
      end)
    end)
  end)

  describe("handle_tab", function()
    describe("on list lines", function()
      it("indents list item by shiftwidth", function()
        vim.bo[buf].shiftwidth = 2
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- Item" })
        vim.api.nvim_win_set_cursor(0, { 1, 2 })
        list.handle_tab()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("  - Item", lines[1])
      end)

      it("caps the indent of a first item at 3 spaces", function()
        vim.bo[buf].shiftwidth = 4
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "1. First item" })
        vim.api.nvim_win_set_cursor(0, { 1, 5 })
        list.handle_tab()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("   1. First item", lines[1])
      end)

      it("keeps a first item at 3 spaces when pressed again", function()
        vim.bo[buf].shiftwidth = 2
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "   - Item" })
        vim.api.nvim_win_set_cursor(0, { 1, 5 })
        list.handle_tab()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("   - Item", lines[1])
      end)

      it("does not outdent an item that is already past 3 spaces", function()
        vim.bo[buf].shiftwidth = 2
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "      - Item" })
        vim.api.nvim_win_set_cursor(0, { 1, 8 })
        list.handle_tab()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("      - Item", lines[1])
      end)

      it("indents checkbox list item", function()
        vim.bo[buf].shiftwidth = 2
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ] Task" })
        vim.api.nvim_win_set_cursor(0, { 1, 6 })
        list.handle_tab()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("  - [ ] Task", lines[1])
      end)

      it("updates cursor position after indent", function()
        vim.bo[buf].shiftwidth = 2
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- Item" })
        vim.api.nvim_win_set_cursor(0, { 1, 4 })
        list.handle_tab()
        local cursor = vim.api.nvim_win_get_cursor(0)
        assert.are.equal(6, cursor[2]) -- original 4 + 2 (shiftwidth)
      end)
    end)

    -- CommonMark only nests an item under the previous one when it starts at that item's
    -- content column (indent + marker + following spaces), so <Tab> must indent to that
    -- column rather than by shiftwidth (#471).
    describe("indenting to the previous item's content column", function()
      ---@param lines string[]
      ---@param cursor integer[]
      ---@return string[] lines, integer[] cursor
      local function tab(lines, cursor)
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
        vim.api.nvim_win_set_cursor(0, cursor)
        list.handle_tab()
        return vim.api.nvim_buf_get_lines(buf, 0, -1, false), vim.api.nvim_win_get_cursor(0)
      end

      it("nests under a 1. item at 3 spaces with shiftwidth=2", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "1. First", "2. Second" }, { 2, 3 })
        assert.are.equal("   1. Second", lines[2])
      end)

      it("nests under a 1. item at 3 spaces with shiftwidth=4", function()
        vim.bo[buf].shiftwidth = 4
        local lines = tab({ "1. First", "2. Second" }, { 2, 3 })
        assert.are.equal("   1. Second", lines[2])
      end)

      it("nests under a 10. item at 4 spaces", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "10. Ten", "11. Eleven" }, { 2, 4 })
        assert.are.equal("    1. Eleven", lines[2])
      end)

      it("nests under a letter item at 3 spaces", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "a) First", "b) Second" }, { 2, 3 })
        assert.are.equal("   a) Second", lines[2])
      end)

      it("nests under a bullet item at 2 spaces", function()
        vim.bo[buf].shiftwidth = 4
        local lines = tab({ "- First", "- Second" }, { 2, 2 })
        assert.are.equal("  - Second", lines[2])
      end)

      it("ignores the checkbox when finding the content column", function()
        vim.bo[buf].shiftwidth = 4
        local lines = tab({ "1. [ ] First", "2. [ ] Second" }, { 2, 7 })
        assert.are.equal("   1. [ ] Second", lines[2])
      end)

      it("uses the spaces actually written after the previous item's marker", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "1.  First", "2.  Second" }, { 2, 4 })
        -- Indent follows the sibling's 2-space gap; the moved item's own gap is normalized as before.
        assert.are.equal("    1. Second", lines[2])
      end)

      it("skips deeper items and blank lines to find the previous sibling", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "1. First", "   - nested", "", "2. Second" }, { 4, 3 })
        assert.are.equal("   1. Second", lines[4])
      end)

      it("nests relative to a sibling that is itself nested", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "1. First", "   1. Child", "   2. Other" }, { 3, 6 })
        assert.are.equal("      1. Other", lines[3])
      end)

      it("keeps the cursor on the same text character", function()
        vim.bo[buf].shiftwidth = 2
        local _, cursor = tab({ "1. First", "2. Second" }, { 2, 3 })
        assert.are.equal(6, cursor[2])
      end)

      it("falls back to shiftwidth when the previous item is the parent", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "1. First", "   1. Child" }, { 2, 6 })
        assert.are.equal("     1. Child", lines[2])
      end)

      it("caps an only child at 3 spaces past the parent's content column", function()
        vim.bo[buf].shiftwidth = 4
        local lines = tab({ "1. First", "   1. Child" }, { 2, 6 })
        assert.are.equal("      1. Child", lines[2])
      end)

      it("finds the previous item across a lazy continuation line", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "1. long item", "wrapped text", "2. b" }, { 3, 3 })
        assert.are.equal("   1. b", lines[3])
      end)

      it("finds a nested previous item's sibling across its lazy continuation line", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "1. a", "   - x", "wrapped text", "2. b" }, { 4, 3 })
        assert.are.equal("   1. b", lines[4])
      end)

      it("does not treat text after a blank line as a lazy continuation", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "1. a", "", "plain paragraph", "2. b" }, { 4, 3 })
        assert.are.equal("  2. b", lines[4])
      end)

      it("matches the indent of the previous item's existing children", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "- a", "    - b", "- c" }, { 3, 2 })
        assert.are.equal("    - c", lines[3])
      end)

      it("matches existing children nested past blank lines and their own children", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "1. a", "", "    - b", "      - deep", "", "2. c" }, { 6, 3 })
        assert.are.equal("    1. c", lines[6])
      end)

      it("uses the content column when existing children sit too deep to be children", function()
        vim.bo[buf].shiftwidth = 2
        -- 6 spaces under "- " is 4 past the content column: indented code, not a child item.
        local lines = tab({ "- a", "", "      - code", "", "- c" }, { 5, 2 })
        assert.are.equal("  - c", lines[5])
      end)

      it("ignores list-like lines inside fenced code when matching existing children", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "- a", "  ```", "    - code", "  ```", "- c" }, { 5, 2 })
        assert.are.equal("  - c", lines[5])
      end)

      it("finds the real child after fenced code that contains list-like lines", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "1. a", "   ~~~", "     - code", "   ~~~", "   - b", "2. c" }, { 6, 3 })
        assert.are.equal("   1. c", lines[6])
      end)

      it("does not treat a heading as a lazy continuation", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "1. a", "# Heading", "2. b" }, { 3, 3 })
        assert.are.equal("  2. b", lines[3])
      end)

      it("starts a new 1) child list at its first marker", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "1) First", "2) Second" }, { 2, 3 })
        assert.are.equal("   1) Second", lines[2])
      end)

      it("starts a new a. child list at its first marker", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "a. First", "b. Second" }, { 2, 3 })
        assert.are.equal("   a. Second", lines[2])
      end)

      it("starts a new A. child list at its first marker", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "A. First", "B. Second" }, { 2, 3 })
        assert.are.equal("   A. Second", lines[2])
      end)

      it("starts a new A) child list at its first marker", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "A) First", "B) Second" }, { 2, 3 })
        assert.are.equal("   A) Second", lines[2])
      end)

      it("continues an existing child list of the same type", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "1. a", "   1. b", "   2. c", "2. d" }, { 4, 3 })
        assert.are.equal("   3. d", lines[4])
      end)

      it("continues the child list past a grandchild", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "1. a", "   1. b", "      1. deep", "2. d" }, { 4, 3 })
        assert.are.equal("   2. d", lines[4])
      end)

      it("starts a new list when the last child has another type", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "1. a", "   1. b", "   - c", "2. d" }, { 4, 3 })
        assert.are.equal("   1. d", lines[4])
      end)

      it("starts a new list when a paragraph ended the existing child list", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "1. a", "   1. b", "", "   more about a", "2. d" }, { 5, 3 })
        assert.are.equal("   1. d", lines[5])
      end)

      it("keeps the checkbox state", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "1. [ ] a", "2. [x] b" }, { 2, 7 })
        assert.are.equal("   1. [x] b", lines[2])
      end)

      it("keeps a bullet marker as written", function()
        vim.bo[buf].shiftwidth = 2
        local lines = tab({ "- a", "  - b", "* c" }, { 3, 2 })
        assert.are.equal("  * c", lines[3])
      end)

      it("keeps the cursor on the same text character when the marker gets shorter", function()
        vim.bo[buf].shiftwidth = 2
        local lines, cursor = tab({ "10. Ten", "11. Eleven" }, { 2, 6 })
        assert.are.equal("    1. Eleven", lines[2])
        assert.are.equal(9, cursor[2]) -- "11. El|even" -> "    1. El|even"
      end)
    end)

    describe("on non-list lines", function()
      it("falls through to default Tab behavior (does not modify buffer directly)", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "Regular text" })
        vim.api.nvim_win_set_cursor(0, { 1, 4 })
        -- The handler feeds <Tab> keys, which won't execute in test context
        -- but should NOT modify the buffer itself
        list.handle_tab()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        -- Line should be unchanged (Tab key sent but not processed in test)
        assert.are.equal("Regular text", lines[1])
      end)
    end)
  end)

  describe("setup_renumber_autocmds", function()
    it("debounces insert-mode renumber callbacks and keeps normal-mode immediate", function()
      local renumber_module = require("markdown-plus.list.renumber")
      local original_renumber = renumber_module.renumber_ordered_lists
      local original_schedule = vim.schedule
      local original_create_augroup = vim.api.nvim_create_augroup
      local original_create_autocmd = vim.api.nvim_create_autocmd
      local original_timer_start = vim.fn.timer_start
      local original_timer_stop = vim.fn.timer_stop

      local callbacks = {}
      local renumber_calls = 0
      local timer_start_calls = 0
      local timer_stop_calls = 0
      local pending_timer_cb = nil

      renumber_module.renumber_ordered_lists = function()
        renumber_calls = renumber_calls + 1
      end
      vim.schedule = function(fn)
        fn()
      end
      vim.api.nvim_create_augroup = function()
        return 999
      end
      vim.api.nvim_create_autocmd = function(events, opts)
        if type(events) == "string" then
          callbacks[events] = opts.callback
        else
          for _, event in ipairs(events) do
            callbacks[event] = opts.callback
          end
        end
      end
      vim.fn.timer_start = function(_, cb)
        timer_start_calls = timer_start_calls + 1
        pending_timer_cb = cb
        return 1234
      end
      vim.fn.timer_stop = function(_)
        timer_stop_calls = timer_stop_calls + 1
      end

      list.setup_renumber_autocmds()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "1. Item" })
      vim.api.nvim_win_set_cursor(0, { 1, 0 })

      callbacks.TextChangedI({ buf = buf })
      callbacks.TextChangedI({ buf = buf })
      assert.equals(0, renumber_calls)
      assert.equals(2, timer_start_calls)
      assert.equals(1, timer_stop_calls)
      assert.is_not_nil(pending_timer_cb)

      pending_timer_cb()
      assert.equals(1, renumber_calls)

      callbacks.TextChanged({ buf = buf })
      assert.equals(2, renumber_calls)

      renumber_module.renumber_ordered_lists = original_renumber
      vim.schedule = original_schedule
      vim.api.nvim_create_augroup = original_create_augroup
      vim.api.nvim_create_autocmd = original_create_autocmd
      vim.fn.timer_start = original_timer_start
      vim.fn.timer_stop = original_timer_stop
    end)

    it("skips renumbering for non-modifiable buffer in normal mode", function()
      local renumber_module = require("markdown-plus.list.renumber")
      local original_renumber = renumber_module.renumber_ordered_lists
      local original_create_autocmd = vim.api.nvim_create_autocmd

      local callbacks = {}
      local renumber_calls = 0

      renumber_module.renumber_ordered_lists = function()
        renumber_calls = renumber_calls + 1
      end
      vim.api.nvim_create_autocmd = function(events, opts)
        if type(events) == "string" then
          callbacks[events] = opts.callback
        else
          for _, event in ipairs(events) do
            callbacks[event] = opts.callback
          end
        end
      end
      list.setup_renumber_autocmds()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "1. Item" })
      vim.api.nvim_win_set_cursor(0, { 1, 0 })
      vim.bo[buf].modifiable = false

      callbacks.TextChanged({ buf = buf })
      assert.equals(0, renumber_calls)

      renumber_module.renumber_ordered_lists = original_renumber
      vim.api.nvim_create_autocmd = original_create_autocmd
    end)

    it("skips renumbering while the buffer sits below its undo tip", function()
      local renumber_module = require("markdown-plus.list.renumber")
      local original_renumber = renumber_module.renumber_ordered_lists
      local original_create_autocmd = vim.api.nvim_create_autocmd

      local callbacks = {}
      local renumber_calls = 0

      renumber_module.renumber_ordered_lists = function()
        renumber_calls = renumber_calls + 1
      end
      vim.api.nvim_create_autocmd = function(events, opts)
        if type(events) == "string" then
          callbacks[events] = opts.callback
        else
          for _, event in ipairs(events) do
            callbacks[event] = opts.callback
          end
        end
      end
      list.setup_renumber_autocmds()

      -- Numbering that renumber would want to rewrite, so an unguarded pass would
      -- write a fresh undo state on top of whatever `u` just restored.
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "3. one", "4. two", "5. three" })
      vim.api.nvim_win_set_cursor(0, { 2, 0 })

      -- Drop the undo history the seeding created, so `undo` steps back to the seeded
      -- list rather than walking past it to an empty buffer.
      local undolevels = vim.bo[buf].undolevels
      vim.bo[buf].undolevels = -1
      vim.cmd('silent! execute "normal! a \\<BS>\\<Esc>"')
      vim.bo[buf].undolevels = undolevels

      vim.cmd("silent! normal! ozzz")
      callbacks.TextChanged({ buf = buf })
      assert.equals(1, renumber_calls)

      vim.cmd("silent! undo")
      assert.equals(3, vim.api.nvim_buf_line_count(buf))
      callbacks.TextChanged({ buf = buf })
      assert.equals(1, renumber_calls)

      renumber_module.renumber_ordered_lists = original_renumber
      vim.api.nvim_create_autocmd = original_create_autocmd
    end)
  end)

  describe("is_at_undo_tip", function()
    local autocmds = require("markdown-plus.list.autocmds")

    it("is true right after an edit and false after undoing it", function()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "1. one" })
      vim.cmd("silent! normal! ozzz")
      assert.is_true(autocmds.is_at_undo_tip(buf))

      vim.cmd("silent! undo")
      assert.is_false(autocmds.is_at_undo_tip(buf))
    end)

    it("is true again once redo returns to the newest state", function()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "1. one" })
      vim.cmd("silent! normal! ozzz")
      vim.cmd("silent! undo")
      vim.cmd("silent! redo")
      assert.is_true(autocmds.is_at_undo_tip(buf))
    end)

    it("is false for an invalid buffer", function()
      local scratch = vim.api.nvim_create_buf(false, true)
      vim.api.nvim_buf_delete(scratch, { force = true })
      assert.is_false(autocmds.is_at_undo_tip(scratch))
    end)
  end)

  describe("handle_normal_o", function()
    it("creates next parent ordered item when on last nested child", function()
      vim.bo[buf].shiftwidth = 2
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
        "1. Parent",
        "  - Child one",
        "  - Child two",
      })
      vim.api.nvim_win_set_cursor(0, { 3, 2 })

      list.handle_normal_o()

      local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("2. ", lines[4])
    end)

    it("creates next parent item when last child has partial indent", function()
      vim.bo[buf].shiftwidth = 4
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
        "1. Parent",
        "   - Child one", -- 3-space indent (formatter-style)
        "   - Child two",
      })
      vim.api.nvim_win_set_cursor(0, { 3, 5 })

      list.handle_normal_o()

      local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("2. ", lines[4])
    end)

    it("creates next parent item when the last child sits at the content column (#471)", function()
      vim.bo[buf].shiftwidth = 2
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
        "1. Parent",
        "   - Child one",
        "   - Child two",
      })
      vim.api.nvim_win_set_cursor(0, { 3, 5 })

      list.handle_normal_o()

      local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("2. ", lines[4])
    end)

    it("creates next parent item two levels deep at the content column (#471)", function()
      vim.bo[buf].shiftwidth = 2
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
        "1. Parent",
        "   1. Child",
        "      - Grandchild",
      })
      vim.api.nvim_win_set_cursor(0, { 3, 8 })

      list.handle_normal_o()

      local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("   2. ", lines[4])
    end)

    it("continues a loose nested list when a sibling follows a blank line", function()
      vim.bo[buf].shiftwidth = 2
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
        "1. Parent",
        "",
        "   - x",
        "",
        "   - y",
      })
      vim.api.nvim_win_set_cursor(0, { 3, 5 })

      list.handle_normal_o()

      local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("   - ", lines[4])
    end)

    it("creates next parent item when the last child of a loose list is followed by a blank line", function()
      vim.bo[buf].shiftwidth = 2
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
        "1. Parent",
        "",
        "   - x",
        "",
        "2. Next",
      })
      vim.api.nvim_win_set_cursor(0, { 3, 5 })

      list.handle_normal_o()

      local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("2. ", lines[4])
    end)

    it("creates next sibling child when current child is not last", function()
      vim.bo[buf].shiftwidth = 2
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
        "1. Parent",
        "  - Child one",
        "  - Child two",
      })
      vim.api.nvim_win_set_cursor(0, { 2, 2 })

      list.handle_normal_o()

      local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("  - ", lines[3])
      assert.are.equal("  - Child two", lines[4])
    end)

    -- The parent hop only makes sense for an unordered child: an ordered child has a next
    -- number of its own, and jumping to the parent silently abandons that sequence.
    it("continues the nested ordered list on its last item rather than the parent", function()
      vim.bo[buf].shiftwidth = 4
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
        "1. Parent",
        "   1. Child one",
        "   2. Child two",
      })
      vim.api.nvim_win_set_cursor(0, { 3, 6 })

      list.handle_normal_o()

      local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("   3. ", lines[4])
    end)

    it("continues a nested ordered list even when a later parent item follows", function()
      vim.bo[buf].shiftwidth = 4
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
        "1. Parent one",
        "   1. Child one",
        "   2. Child two",
        "2. Parent two",
      })
      vim.api.nvim_win_set_cursor(0, { 3, 6 })

      list.handle_normal_o()

      local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("   3. ", lines[4])
      assert.are.equal("2. Parent two", lines[5])
    end)
  end)

  describe("handle_shift_tab", function()
    describe("on list lines", function()
      it("outdents list item by shiftwidth", function()
        vim.bo[buf].shiftwidth = 2
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "  - Item" })
        vim.api.nvim_win_set_cursor(0, { 1, 4 })
        list.handle_shift_tab()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- Item", lines[1])
      end)

      it("outdents ordered list item by shiftwidth", function()
        vim.bo[buf].shiftwidth = 4
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "    1. First item" })
        vim.api.nvim_win_set_cursor(0, { 1, 8 })
        list.handle_shift_tab()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("1. First item", lines[1])
      end)

      it("does not outdent if already at root level", function()
        vim.bo[buf].shiftwidth = 4
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- Item" })
        vim.api.nvim_win_set_cursor(0, { 1, 2 })
        list.handle_shift_tab()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- Item", lines[1]) -- unchanged
      end)

      it("outdents partial indent when indent is less than shiftwidth", function()
        vim.bo[buf].shiftwidth = 4
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "  - Item" }) -- only 2 spaces
        vim.api.nvim_win_set_cursor(0, { 1, 4 })
        list.handle_shift_tab()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- Item", lines[1]) -- outdented to root
      end)

      it("outdents 3-space indent with shiftwidth=4 (formatter mismatch)", function()
        vim.bo[buf].shiftwidth = 4
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "   1. Item" }) -- 3 spaces (formatter-style)
        vim.api.nvim_win_set_cursor(0, { 1, 6 })
        list.handle_shift_tab()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("1. Item", lines[1])
      end)

      it("updates cursor position correctly after partial outdent", function()
        vim.bo[buf].shiftwidth = 4
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "   - Item" }) -- 3 spaces
        vim.api.nvim_win_set_cursor(0, { 1, 6 })
        list.handle_shift_tab()
        local cursor = vim.api.nvim_win_get_cursor(0)
        assert.are.equal(3, cursor[2]) -- original 6 - 3 (actual indent removed)
      end)

      it("adopts parent marker when outdenting partial indent with smart_outdent", function()
        vim.bo[buf].shiftwidth = 4
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
          "1. Parent",
          "   - Child", -- 3-space indent (formatter-style)
        })
        vim.api.nvim_win_set_cursor(0, { 2, 6 })
        list.handle_shift_tab()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("2. Child", lines[2])
      end)

      it("updates cursor position after outdent", function()
        vim.bo[buf].shiftwidth = 2
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "  - Item" })
        vim.api.nvim_win_set_cursor(0, { 1, 6 })
        list.handle_shift_tab()
        local cursor = vim.api.nvim_win_get_cursor(0)
        assert.are.equal(4, cursor[2]) -- original 6 - 2 (shiftwidth)
      end)

      it("clamps cursor to 0 if would go negative", function()
        vim.bo[buf].shiftwidth = 4
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "    - Item" })
        vim.api.nvim_win_set_cursor(0, { 1, 2 }) -- cursor in indent area
        list.handle_shift_tab()
        local cursor = vim.api.nvim_win_get_cursor(0)
        assert.are.equal(0, cursor[2]) -- clamped to 0
      end)

      it("adopts parent ordered marker when outdenting nested unordered item", function()
        vim.bo[buf].shiftwidth = 2
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
          "1. Parent",
          "  - Child",
        })
        vim.api.nvim_win_set_cursor(0, { 2, 4 })

        list.handle_shift_tab()

        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("2. Child", lines[2])
      end)

      it("preserves checkbox state while adopting parent ordered marker", function()
        vim.bo[buf].shiftwidth = 2
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
          "1. Parent",
          "  - [x] Done task",
        })
        vim.api.nvim_win_set_cursor(0, { 2, 8 })

        list.handle_shift_tab()

        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("2. [x] Done task", lines[2])
      end)

      it("adopts letter markers from parent letter list when outdenting", function()
        vim.bo[buf].shiftwidth = 2
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
          "a. First",
          "b. Second",
          "  - Child",
        })
        vim.api.nvim_win_set_cursor(0, { 3, 4 })

        list.handle_shift_tab()

        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("c. Child", lines[3])
      end)

      it("preserves original marker when smart_outdent is disabled", function()
        list.setup({
          list = {
            smart_outdent = false,
          },
        })

        vim.bo[buf].shiftwidth = 2
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
          "1. Parent",
          "  - Child",
        })
        vim.api.nvim_win_set_cursor(0, { 2, 4 })

        list.handle_shift_tab()

        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        assert.are.equal("- Child", lines[2])

        list.setup({})
      end)
    end)

    -- Children nested at the parent's content column (what <Tab> now produces, and what
    -- prettier/mdformat write) must outdent back to the parent's indent, not by shiftwidth (#471).
    describe("returning to the parent's indent", function()
      ---@param lines string[]
      ---@param cursor integer[]
      ---@return string[] lines, integer[] cursor
      local function shift_tab(lines, cursor)
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
        vim.api.nvim_win_set_cursor(0, cursor)
        list.handle_shift_tab()
        return vim.api.nvim_buf_get_lines(buf, 0, -1, false), vim.api.nvim_win_get_cursor(0)
      end

      it("outdents a 3-space child under 1. to the root with shiftwidth=2", function()
        vim.bo[buf].shiftwidth = 2
        local lines = shift_tab({ "1. Parent", "   - Child" }, { 2, 5 })
        assert.are.equal("2. Child", lines[2])
      end)

      it("outdents a 4-space child under 10. to the root", function()
        vim.bo[buf].shiftwidth = 2
        local lines = shift_tab({ "10. Parent", "    - Child" }, { 2, 6 })
        assert.are.equal("11. Child", lines[2])
      end)

      it("outdents one level from two levels deep", function()
        vim.bo[buf].shiftwidth = 2
        local lines = shift_tab({ "1. Parent", "   1. Child", "      - Grandchild" }, { 3, 8 })
        assert.are.equal("   2. Grandchild", lines[3])
      end)

      it("outdents under a bullet parent", function()
        vim.bo[buf].shiftwidth = 4
        local lines = shift_tab({ "- Parent", "  - Child" }, { 2, 4 })
        assert.are.equal("- Child", lines[2])
      end)

      it("finds the parent across a blank line and continuation text", function()
        vim.bo[buf].shiftwidth = 2
        local lines = shift_tab({ "1. Parent", "   more parent text", "", "   - Child" }, { 4, 5 })
        assert.are.equal("2. Child", lines[4])
      end)

      it("keeps the cursor on the same text character", function()
        vim.bo[buf].shiftwidth = 2
        local _, cursor = shift_tab({ "1. Parent", "   - Child" }, { 2, 7 })
        assert.are.equal(5, cursor[2]) -- "Ch|ild": col 7 -> col 5 in "2. Child"
      end)

      it("keeps the marker when smart_outdent is disabled", function()
        list.setup({ list = { smart_outdent = false } })
        vim.bo[buf].shiftwidth = 2
        local lines = shift_tab({ "1. Parent", "   - Child" }, { 2, 5 })
        list.setup({})
        assert.are.equal("- Child", lines[2])
      end)

      it("finds the parent across a lazy continuation line", function()
        vim.bo[buf].shiftwidth = 2
        local lines = shift_tab({ "1. Parent", "wrapped text", "   - Child" }, { 3, 5 })
        assert.are.equal("2. Child", lines[3])
      end)
    end)

    describe("on non-list lines", function()
      it("falls through to default Shift-Tab behavior (does not modify buffer directly)", function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "    Regular text" })
        vim.api.nvim_win_set_cursor(0, { 1, 6 })
        -- The handler feeds <S-Tab> keys, which won't execute in test context
        -- but should NOT modify the buffer itself
        list.handle_shift_tab()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        -- Line should be unchanged (S-Tab key sent but not processed in test)
        assert.are.equal("    Regular text", lines[1])
      end)
    end)
  end)

  describe("HTML block awareness in renumbering", function()
    it("ignores list-like lines inside HTML blocks when grouping", function()
      local lines = {
        "1. Outside",
        "<div>",
        "2. inside html",
        "</div>",
        "",
        "1. Next",
      }

      local groups = list.find_list_groups(lines)

      assert.are.equal(2, #groups)
      assert.are.equal(1, groups[1].items[1].line_num)
      assert.are.equal(6, groups[2].items[1].line_num)
    end)

    it("does not renumber list-like lines inside HTML blocks", function()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
        "1. One",
        "2. Two",
        "<div>",
        "9. pseudo list in html",
        "</div>",
        "",
        "1. Three",
        "5. Four",
      })

      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("9. pseudo list in html", result[4])
      assert.are.equal("1. Three", result[7])
      assert.are.equal("2. Four", result[8])
    end)

    it("includes HTML lines when awareness is disabled", function()
      local renumber = require("markdown-plus.list.renumber")
      renumber.set_html_awareness(false)

      local groups = list.find_list_groups({
        "1. One",
        "<div>",
        "2. inside html",
        "</div>",
      })

      assert.are.equal(2, #groups)
      assert.are.equal(1, groups[1].items[1].line_num)
      assert.are.equal(3, groups[2].items[1].line_num)

      renumber.set_html_awareness(true)
    end)
  end)

  describe("shared helpers", function()
    local shared = require("markdown-plus.list.shared")
    local parser = require("markdown-plus.list.parser")

    it("extract_list_content from checkbox item returns content after marker", function()
      local line = "- [x] Task done"
      local info = parser.parse_list_line(line, 1)
      assert.is_not_nil(info)
      local content = shared.extract_list_content(line, info)
      assert.are.equal("Task done", content)
    end)

    it("find_parent_list_at_indent finds parent at target indent", function()
      local lines = {
        [1] = "1. parent",
        [2] = "   1. child",
        [3] = "   2. child two",
      }
      local parent_info, parent_row = shared.find_parent_list_at_indent(3, 0, lines)
      assert.is_not_nil(parent_info)
      assert.are.equal(1, parent_row)
      assert.are.equal("ordered", parent_info.type)
    end)

    it("find_parent_list_at_indent returns nil when no parent exists", function()
      local lines = {
        [1] = "- unordered",
        [2] = "   1. child",
      }
      local parent_info = shared.find_parent_list_at_indent(2, 0, lines)
      assert.is_nil(parent_info)
    end)
  end)

  describe("renumber undo integration", function()
    local renumber = require("markdown-plus.list.renumber")

    -- Neovim starts a new undo block whenever it waits for input, so a renumber that fires
    -- from the debounced insert-mode path lands in its own block and costs a second `u`.
    -- A `-s` script replay never idles, so the split only shows up if the sync is forced.
    ---@return nil
    local function force_undo_sync()
      vim.bo[buf].undolevels = vim.bo[buf].undolevels
    end

    ---@return nil
    local function seed_lazy_list()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "1. one", "1. two", "1. three" })
      force_undo_sync()
      vim.api.nvim_win_set_cursor(0, { 2, 0 })
      vim.cmd("silent! normal! ozzz")
      force_undo_sync()
    end

    it("folds an automatic renumber into the edit that triggered it", function()
      seed_lazy_list()
      renumber.renumber_ordered_lists({ undojoin = true })
      assert.are.same({ "1. one", "2. two", "zzz", "1. three" }, vim.api.nvim_buf_get_lines(buf, 0, -1, false))

      vim.cmd("silent! undo")
      assert.are.same({ "1. one", "1. two", "1. three" }, vim.api.nvim_buf_get_lines(buf, 0, -1, false))
    end)

    it("leaves a manual renumber as its own undo step", function()
      seed_lazy_list()
      renumber.renumber_ordered_lists()

      vim.cmd("silent! undo")
      -- Only the renumber is reverted; the edit survives.
      assert.are.same({ "1. one", "1. two", "zzz", "1. three" }, vim.api.nvim_buf_get_lines(buf, 0, -1, false))
    end)

    it("does not swallow the next edit when there is nothing to renumber", function()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "1. one", "2. two" })
      force_undo_sync()
      vim.cmd("silent! normal! GAx")
      force_undo_sync()

      -- Already canonical, so no write happens and no join flag may be left pending.
      renumber.renumber_ordered_lists({ undojoin = true })

      -- No sync or normal-mode command here: either would clear a dangling join flag.
      vim.api.nvim_buf_set_lines(buf, 1, 2, false, { "2. twoxy" })
      vim.cmd("silent! undo")
      assert.are.equal("2. twox", vim.api.nvim_buf_get_lines(buf, 0, -1, false)[2])
    end)

    it("survives an undojoin attempted right after an undo", function()
      seed_lazy_list()
      vim.cmd("silent! undo")

      -- `undojoin` raises E790 in this position; it must be swallowed, not propagated.
      assert.has_no.errors(function()
        renumber.renumber_ordered_lists({ undojoin = true })
      end)
    end)

    it("still renumbers normally with the join enabled", function()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "1. one", "5. two", "9. three" })
      force_undo_sync()
      renumber.renumber_ordered_lists({ undojoin = true })
      assert.are.same({ "1. one", "2. two", "3. three" }, vim.api.nvim_buf_get_lines(buf, 0, -1, false))
    end)
  end)

  describe("renumber_from", function()
    it("correctly renumbers misnumbered ordered list", function()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
        "1. a",
        "1. b",
        "1. c",
      })

      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("1. a", result[1])
      assert.are.equal("2. b", result[2])
      assert.are.equal("3. c", result[3])
    end)

    it("doesn't renumber misnumbered ordered list in non-modifiable buffer", function()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
        "1. a",
        "1. b",
        "1. c",
      })
      vim.bo[buf].modifiable = false

      list.renumber_ordered_lists()

      local result = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      assert.are.equal("1. a", result[1])
      assert.are.equal("1. b", result[2])
      assert.are.equal("1. c", result[3])
    end)
  end)

  -- Regression: an empty task item with the marker at end of line (trailing whitespace
  -- trimmed) used to parse as a plain `-` item with content "[ ]", so <CR> created a new
  -- `- ` item instead of breaking out of the list. See issue #387.
  describe("<CR> on an empty checkbox item (#387)", function()
    local handlers = require("markdown-plus.list.handlers")

    before_each(function()
      insert_mode.map_default(
        "i",
        "<CR>",
        "<Plug>(MarkdownPlusListEnter)",
        handlers.skip_in_codeblock(list.handle_enter, "<CR>", "i"),
        buf
      )
    end)

    after_each(function()
      insert_mode.unmap_default("i", "<CR>", "<Plug>(MarkdownPlusListEnter)", buf)
    end)

    it("breaks out of the list on an unchecked empty task at EOL", function()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [ ]" })
      local result = insert_mode.press("<CR>", 1, 5)
      assert.are.same({ "" }, result.lines)
    end)

    it("breaks out of the list on a checked empty task at EOL", function()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [x]" })
      local result = insert_mode.press("<CR>", 1, 5)
      assert.are.same({ "" }, result.lines)
    end)

    it("breaks out of the list on an empty ordered task at EOL", function()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "1. [ ]" })
      local result = insert_mode.press("<CR>", 1, 6)
      assert.are.same({ "" }, result.lines)
    end)

    it("keeps the indentation when breaking out of a nested empty task", function()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- parent", "  - [ ]" })
      local result = insert_mode.press("<CR>", 2, 7)
      assert.are.same({ "- parent", "  " }, result.lines)
    end)

    it("continues the list with a fresh unchecked checkbox when the task has content", function()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- [x] task" })
      local result = insert_mode.press("<CR>", 1, 10)
      assert.are.same({ "- [x] task", "- [ ] " }, result.lines)
    end)

    it("still breaks out of a plain empty list item", function()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "- " })
      local result = insert_mode.press("<CR>", 1, 2)
      assert.are.same({ "" }, result.lines)
    end)
  end)
end)
