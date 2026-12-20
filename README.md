


<div align="center">

[![GitHub release (latest by date)](https://img.shields.io/github/v/release/yousefhadder/markdown-plus.nvim?style=flat-square&logo=github&color=blue)](https://github.com/yousefhadder/markdown-plus.nvim/releases)
[![LuaRocks](https://img.shields.io/luarocks/v/yousefhadder/markdown-plus.nvim?style=flat-square&logo=lua&color=purple)](https://luarocks.org/modules/yousefhadder/markdown-plus.nvim)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=flat-square)](https://opensource.org/licenses/MIT)

[![Tests](https://img.shields.io/github/actions/workflow/status/yousefhadder/markdown-plus.nvim/ci.yml?branch=main&style=flat-square&logo=github&label=Tests)](https://github.com/yousefhadder/markdown-plus.nvim/actions/workflows/ci.yml)
[![Neovim](https://img.shields.io/badge/Neovim%200.11+-green.svg?style=flat-square&logo=neovim&label=Neovim)](https://neovim.io)
[![Lua](https://img.shields.io/badge/Lua%205.1+-blue.svg?style=flat-square&logo=lua&label=Lua)](https://www.lua.org/)

[![GitHub stars](https://img.shields.io/github/stars/yousefhadder/markdown-plus.nvim?style=flat-square&logo=github)](https://github.com/yousefhadder/markdown-plus.nvim/stargazers)
[![GitHub issues](https://img.shields.io/github/issues/yousefhadder/markdown-plus.nvim?style=flat-square&logo=github)](https://github.com/yousefhadder/markdown-plus.nvim/issues)
<!-- ALL-CONTRIBUTORS-BADGE:START - Do not remove or modify this section -->
[![All Contributors](https://img.shields.io/badge/all_contributors-22-orange.svg?style=flat-square)](#contributors-)
<!-- ALL-CONTRIBUTORS-BADGE:END -->
![507DBB8A-996C-44B7-88BE-ABB7BC1BFD92_1_201_a](https://github.com/user-attachments/assets/8f6b9adf-13ce-4418-b6cf-1196784bda45)

</div>

A comprehensive Neovim plugin that provides modern markdown editing capabilities, implementing features found in popular editors like Typora, Mark Text, and Obsidian.

> [!NOTE]
> **v2.0 includes breaking changes.** Please read the migration guide before upgrading: [v2.0 Migration Guide (Wiki)](https://github.com/YousefHadder/markdown-plus.nvim/wiki/09.v2.0-Migration-Guide).

**Key Features:** Zero dependencies • Works with any filetype • Full test coverage (85%+) • Extensively documented

Table formatting escapes literal pipes in cell content, preserving cell boundaries through repeated formatting, edits,
and CSV conversion. Terminal backslashes in cells are preserved when parsing and formatting, including rows without
a closing pipe.

The table cell popup (`<localleader>te`) saves with `<CR>` or `:write`. If the source buffer changes while the popup is
open, saving is rejected instead of overwriting newer edits, even when the changes are outside the table. The popup
stays open with your text intact; copy it before closing and reopening the editor on the current source cell.
Missing source windows/buffers or a nonmodifiable source likewise leave the popup text available.
Writing the source without editing its text does not invalidate the popup. Actual text edits (even if undone) and
source reloads do invalidate it.
Closing or cancelling the popup during a save aborts that save without updating the source.

Code-block language-picker actions and confirmed footnote deletion always target the buffer where they began. If its
text differs from when the dialog opened, or its source window/buffer is closed or the buffer is unloaded or
nonmodifiable, the operation is canceled with an error notification instead of using stale coordinates.
Writing or autosaving unchanged source text does not cancel the action. Restoring the exact original text also
allows completion; changes followed by a write are still rejected when the text differs.

## Examples features

https://github.com/user-attachments/assets/493361af-f191-4faf-ac1c-4da01222e37d

https://github.com/user-attachments/assets/5ddbc02c-68ba-44f0-8cc0-41807a23e788

## Similar plugins

- [obsidian.nvim](https://github.com/obsidian-nvim/obsidian.nvim) - A Neovim plugin for writing and navigating Obsidian vaults with features like autocompletion for notes/tags, link navigation, image pasting, and daily notes.
- [markdown.nvim](https://github.com/tadmccorkle/markdown.nvim) - Configurable tools for markdown editing including inline style toggling (bold/italic/code), table of contents generation, list management, link handling, and heading navigation.
- [mkdnflow.nvim](https://github.com/jakewvincent/mkdnflow.nvim) - A comprehensive markdown notebook/wiki plugin for fluent navigation with features like link following, to-do lists, table editing, section folding, buffer history navigation, and citation support.
- [mdnotes.nvim](https://github.com/ymich9963/mdnotes.nvim) - A Markdown note-taking plugin with WikiLink support, hyperlink management, asset cleanup, sequential buffer history, table creation, and automatic list continuation.

## Table of Contents

- [Installation](https://github.com/yousefhadder/markdown-plus.nvim/wiki/01.Installation)
- [Features](https://github.com/yousefhadder/markdown-plus.nvim/wiki/02.Features)
- [Configuration](https://github.com/yousefhadder/markdown-plus.nvim/wiki/03.Configuration)
- [Usage](https://github.com/yousefhadder/markdown-plus.nvim/wiki/04.Usage)
- [Keymaps Reference](https://github.com/yousefhadder/markdown-plus.nvim/wiki/05.Keymaps)
- [Customizing Keymaps](https://github.com/yousefhadder/markdown-plus.nvim/wiki/06.Customizing-Keymaps)
- [Contributing](https://github.com/yousefhadder/markdown-plus.nvim/wiki/07.Contributing)
- [Troubleshooting](https://github.com/yousefhadder/markdown-plus.nvim/wiki/08.Troubleshooting)

## Quick Start

**Using lazy.nvim:**

```lua
{
  "yousefhadder/markdown-plus.nvim",
  ft = "markdown",
  opts = {},
}
```

That's it! The plugin will automatically activate with default keymaps when you open a markdown file.

### v2.0 migration notes

- `vim.g.markdown_plus` configuration was removed; call `require("markdown-plus").setup(opts)` (or lazy.nvim `opts = {}`) explicitly.
- Default mappings now use `<localleader>` instead of `<leader>`.
- Internal API change for plugin integrators: `headers.parse_header()` now expects `(line, next_line)` to support setext headings.
- New toggle: `features.html_block_awareness = true` skips formatting/list/header operations inside HTML blocks.
- New heading toggle: `<localleader>ms` switches ATX/setext heading style (H1/H2).
- New thematic-break commands: `<localleader>mh` (insert) and `<localleader>mH` (cycle style).
- Smart list outdent is enabled by default (`list.smart_outdent = true`) for parent-aware marker continuation.
- Smart paste is opt-in (`links.smart_paste.enabled = true`). It rejects local/private destinations, including shared IPv4 space (`100.64.0.0/10`), resolves and pins public host addresses for every request and redirect, and bypasses curl proxy settings to ensure the checked destination is the one contacted. Hostnames must use ASCII/punycode without percent encoding. Each DNS lookup and each curl operation has its own configured `links.smart_paste.timeout` limit. Responses are streamed with a 1 MiB cap and automatic HTTP decompression is disabled to prevent compressed-response amplification. HTML metadata extraction scans tags without repeatedly rescanning the remaining page, including on malformed input. Fetched and manually entered titles are escaped as Markdown link text so title content cannot close the link or become raw HTML.
- Pending smart paste preserves typing before or after its placeholder, list marker and checkbox changes (including empty `[]` states and completion timestamps), list newlines, callout conversion, link and image insertion, footnote-reference and table-break insertion, automatic list renumbering, and unrelated buffer edits. Editing, replacing, or deleting the placeholder cancels completion with a warning instead of overwriting your changes. Abandoned pastes do not open manual-title prompts; edits made after a prompt opens are checked again before completion.
- New list marker spacing: set `list.whitespace = "shiftwidth"` (with `list.whitespace_width`, default 4) to align list content to a fixed-width block instead of collapsing to a single space, keeping continuation lines aligned. Defaults to `"single"` (unchanged). Note: Markdown formatters that enforce single-space list markers (e.g. Prettier) will override this on format/save.
- New checkbox sync: set `list.checkbox_sync = true` so toggling a checkbox also updates its children and parents (a parent is checked only when all its managed children are). Edits that reshape a task list — indenting, outdenting, adding, deleting, moving or pasting items, or typing a checkbox state by hand — update the affected parents too. Sync manages `[ ]`, `[x]`/`[X]`, and configured in-between states; unlisted states are left alone. Defaults to `false`.
- New checkbox state cycling: set `list.checkbox_states` (e.g. `{ " ", "/", "x" }`) and press `<localleader>mX` (normal/visual, or `<Plug>(MarkdownPlusCycleCheckbox)`) to step a checkbox through every state. With sync enabled, a partly done parent keeps its configured in-between state or falls back to the first in-between state (`[ ]` if none is configured). The toggle (`<localleader>mx`) is unchanged.
- New list type toggling: the `<localleader>lt` prefix toggles list types — press it, then a type key (`u` unordered, `t` task, `n` `1.`, `N` `1)`, `l` `a.`, `L` `A.`, `p` `a)`, `P` `A)`, `c` clear) to toggle the current line or selection. These are real nested keymaps, so which-key shows the menu after the prefix. Works in normal and visual mode; each type also has a `<Plug>` mapping. Prefer an indefinitely-waiting picker? Bind `<Plug>(MarkdownPlusToggleListPick)` to `<localleader>lt` yourself.
- New formatting escape toggle: `<localleader>me` (visual mode) escapes/unescapes markdown punctuation.
- Code block module is now first-class: `<localleader>mc` insert/wrap, `]b`/`[b` navigate, `<localleader>mC` change language.
- Formatting defaults moved to avoid key collisions: strikethrough `<localleader>mS`, inline code `<localleader>m\``, highlight `<localleader>m=`, clear formatting `<localleader>mF`.
- If needed, set `vim.g.maplocalleader = "\\"` (or your preferred key) before plugin setup.

### TOC window commands

Buffers matching `filetypes` provide `:Toc` (vertical split), `:Toch` (horizontal split), and `:Toct` (new tab). When
leaving those filetypes, reconfiguring, disabling the feature, or tearing down, markdown-plus removes only commands
it registered and that have not since been replaced; pre-existing and replacement commands remain untouched.

**Want to customize?**

```lua
{
  "yousefhadder/markdown-plus.nvim",
  ft = "markdown",
  opts = {
    -- Your custom configuration here
  },
}
```

See [Configuration](https://github.com/YousefHadder/markdown-plus.nvim/wiki/03.Configuration) for all available options.

For keymaps, the supported config shape is:

```lua
opts = {
  keymaps = {
    enabled = true, -- master toggle for default markdown-plus keymaps
  },
  table = {
    keymaps = {
      enabled = true, -- table feature keymaps
    },
  },
}
```

Use `<Plug>(MarkdownPlus...)` mappings for custom remaps instead of undocumented top-level `keymaps.*` action keys.

### Filetype transitions

`filetypes` controls automatic activation, including changes to an already-open buffer:

```lua
require("markdown-plus").setup({
  filetypes = { "markdown", "text", "txt" },
})
```

Leaving the configured filetypes removes that buffer's plugin-owned default mappings, automatic list-renumbering callbacks and pending work, and owned TOC commands. Returning to a configured filetype reinstalls them without affecting other buffers. User mappings (including custom `<Plug>` mappings), foreign replacement mappings, and foreign commands remain intact.

### Module enablement

Code-block and table features activate only when both their `features.*` flag and their module-level `enabled` flag are true. To disable automatic activation for these modules:

```lua
require("markdown-plus").setup({
  code_block = { enabled = false },
  table = { enabled = false },
})
```

Calling `setup()` again applies these switches to already-open matching buffers and future buffers. Disabling a module removes its plugin-owned default mappings without deleting user mappings.

The legacy text-formatting mapping `<localleader>mw` is controlled by `features.text_formatting`, independently of `code_block.enabled`.

To keep the features and their `<Plug>` mappings available while disabling only default keybindings, use `keymaps.enabled = false`, or `table.keymaps.enabled = false` for table defaults only.

## Interop with other plugins

markdown-plus maps keys other plugins commonly own: `<BS>`, `<CR>`, `<Tab>`, `<S-Tab>`, `<A-CR>` (insert), `o` / `O` (normal) and the table cell navigation keys `<A-h>` / `<A-j>` / `<A-k>` / `<A-l>` (insert). In its own context — a list for the list keys, a table for the navigation keys — markdown-plus acts. **Everywhere else it hands the key back** instead of reimplementing the default behavior. No configuration required — this is always on.

For each such keypress outside markdown-plus's own context it resolves what would have run instead: a non-markdown-plus buffer-local mapping → a global mapping → the raw key. Resolution happens per keypress, so lazily-mapping plugins (`InsertEnter` and friends) are still found after setup. That keeps working:

- other plugins' mappings — mini.pairs `<BS>`/`<CR>`, blink.cmp / nvim-cmp `<CR>`/`<Tab>`, LuaSnip and copilot.lua `<Tab>`
- your own mappings for those keys, expression mappings included
- native behavior when nothing else is mapped: counts (`3o`), `autoindent`, `formatoptions` comment continuation, `backspace` semantics
- fenced code blocks, where markdown-plus never acts and always defers
- `<A-h/j/k/l>` outside a table, where your window-mover, snippet or terminal mapping runs instead (with no mapping at all, the key still falls back to plain cursor movement)

Plugins that *capture* the mapping they displace (blink.cmp's `fallback`, copilot.lua's passthrough) are handled: handing our own `<Plug>` back terminates in native behavior rather than bouncing forever.

Vimscript expression mappings retain their key encoding: `'<Tab>'` produces a real Tab, and a returned foreign `<Plug>` runs its mapping instead of inserting its name. Unicode comparisons and stored expression backslashes stay intact, even with `cpo-=B`, without changing your `cpoptions` value. With result keycode replacement disabled, returned text preserves Unicode, backslashes, and escaped (`'<lt>Tab>'`) or computed literal notation; an explicit `replace_keycodes = true` requests Neovim's native, option-dependent replacement behavior. Lua expression callbacks continue to honor their `replace_keycodes` setting, including already-encoded results.

### Taking over a key yourself

Map the key yourself and ask whether markdown-plus would have acted, via `require("markdown-plus").in_list_context(kind)` — `kind` is `"enter"` (default), `"backspace"` or `"indent"`. It is read-only and cheap, so it is safe from an expression mapping.

mini.pairs `<BS>` with list-marker deletion preserved:

```lua
vim.keymap.set("i", "<BS>", function()
  if require("markdown-plus").in_list_context("backspace") then
    return "<Plug>(MarkdownPlusListBackspace)"
  end
  return require("mini.pairs").bs()
end, { expr = true, buffer = true })
```

Completion `<CR>`: confirm when the menu is open, continue the list otherwise:

```lua
vim.keymap.set("i", "<CR>", function()
  if vim.fn.pumvisible() == 1 then
    return "<C-y>"
  end
  if require("markdown-plus").in_list_context("enter") then
    return "<Plug>(MarkdownPlusListEnter)"
  end
  return "<CR>"
end, { expr = true, buffer = true })
```

`<Tab>`: let a snippet jump win, keep list indentation:

```lua
vim.keymap.set("i", "<Tab>", function()
  if vim.snippet.active({ direction = 1 }) then
    return "<Cmd>lua vim.snippet.jump(1)<CR>"
  end
  if require("markdown-plus").in_list_context("indent") then
    return "<Plug>(MarkdownPlusListIndent)"
  end
  return "<Tab>"
end, { expr = true, buffer = true })
```

> [!IMPORTANT]
> Ask the snippet engine **explicitly**, as above. A buffer-local mapping shadows the global
> `<Tab>` your snippet plugin installed, and returning `"<Tab>"` from it does not fall through to
> that global mapping — Neovim resolves the buffer-local one first, and its own recursion guard
> then terminates in a literal tab. Swap the two `vim.snippet` calls for your plugin's equivalents
> (`require("luasnip").jumpable(1)` / `.jump(1)`, and so on) if you do not use the built-in engine.
>
> This is only a concern when *you* own the key. markdown-plus's own default `<Tab>` resolves and
> runs the mapping it displaced, global ones included — that is what the section above describes.

Each kind answers "would the handler act here?":

- `"enter"` — broadest: on a list item line *and* on a wrapped continuation line under one.
- `"indent"` — anywhere on a list item line.
- `"backspace"` — narrowest: only where the marker would actually be removed (cursor in the marker zone, at the start of list content). Mid-content it is `false`, because `<BS>` there belongs to your pairs plugin, not to us.

Every kind is `false` inside a fenced code block, whatever the line looks like — a `- item` in a
` ```markdown ` fence included. markdown-plus never acts there, so neither does the predicate.

There is no dedicated `<A-CR>` kind. Use `in_list_context("enter")` when composing an `<A-CR>` mapping: it recognizes marker lines and continuation lines, matching `continue_list_content`. `"indent"` is for `<Tab>`/`<S-Tab>` and only recognizes marker lines.

Continuation recognition looks back at most 20 lines for the item's marker. Starting on `- item` and typing content after each `<A-CR>`, presses 1-21 add continuation lines; press 22 falls back to the other `<A-CR>` mapping (or native behavior) because the marker is now 21 lines above the cursor. This inherited bound keeps per-key scanning bounded, but does not support arbitrarily long items. The `"enter"` predicate shares this limit.

A pre-existing **buffer-local** mapping stops markdown-plus from installing its default for that key at all, so map buffer-locally (as above) or disable default keymaps first. To leave the table navigation keys entirely unmapped, set `table = { keymaps = { insert_mode_navigation = false } }`.

For contributors, `lua/markdown-plus/keymap_fallback.lua` keeps the existing `run`, `resolve`, and `reset` entry points. Its internal `keymap/` submodules separate recursion guards, mapping resolution, key feeding, and shared types; callers should continue using `markdown-plus.keymap_fallback`.

See `:help markdown-plus-interop` for the full reference.

## License

MIT License - see [LICENSE](./LICENSE) file for details.

## Contributors ✨

Thanks goes to these wonderful people ([emoji key](https://allcontributors.org/docs/en/emoji-key)):

<!-- ALL-CONTRIBUTORS-LIST:START - Do not remove or modify this section -->
<!-- prettier-ignore-start -->
<!-- markdownlint-disable -->
<table>
  <tbody>
    <tr>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/neo451"><img src="https://avatars.githubusercontent.com/u/111681693?v=4&size=100" width="100px" height="100px" alt="neo451"/><br /><sub><b>neo451</b></sub></a><br /><a href="#ideas-neo451" title="Ideas, Planning, & Feedback">🤔</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/SuniRein"><img src="https://avatars.githubusercontent.com/u/64690248?v=4&size=100" width="100px" height="100px" alt="SuniRein"/><br /><sub><b>SuniRein</b></sub></a><br /><a href="https://github.com/YousefHadder/markdown-plus.nvim/issues?q=author%3ASuniRein" title="Bug reports">🐛</a> <a href="https://github.com/YousefHadder/markdown-plus.nvim/commits?author=SuniRein" title="Code">💻</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/Jaehaks"><img src="https://avatars.githubusercontent.com/u/26200835?v=4&size=100" width="100px" height="100px" alt="Jaehaks"/><br /><sub><b>Jaehaks</b></sub></a><br /><a href="#ideas-Jaehaks" title="Ideas, Planning, & Feedback">🤔</a> <a href="https://github.com/YousefHadder/markdown-plus.nvim/issues?q=author%3AJaehaks" title="Bug reports">🐛</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/VectorZeroAI"><img src="https://avatars.githubusercontent.com/u/222407581?v=4&size=100" width="100px" height="100px" alt="Null"/><br /><sub><b>Null</b></sub></a><br /><a href="https://github.com/YousefHadder/markdown-plus.nvim/issues?q=author%3AVectorZeroAI" title="Bug reports">🐛</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://www.buaa.edu.cn/"><img src="https://avatars.githubusercontent.com/u/151506788?v=4&size=100" width="100px" height="100px" alt="赵泽文(Zhao Zev)"/><br /><sub><b>赵泽文(Zhao Zev)</b></sub></a><br /><a href="#ideas-Zevan770" title="Ideas, Planning, & Feedback">🤔</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/coglinks"><img src="https://avatars.githubusercontent.com/u/103402972?v=4&size=100" width="100px" height="100px" alt="coglinks"/><br /><sub><b>coglinks</b></sub></a><br /><a href="https://github.com/YousefHadder/markdown-plus.nvim/issues?q=author%3Acoglinks" title="Bug reports">🐛</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/levYatsishin"><img src="https://avatars.githubusercontent.com/u/58232690?v=4&size=100" width="100px" height="100px" alt="Leo Yatsishin"/><br /><sub><b>Leo Yatsishin</b></sub></a><br /><a href="#ideas-levYatsishin" title="Ideas, Planning, & Feedback">🤔</a></td>
    </tr>
    <tr>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/jemag"><img src="https://avatars.githubusercontent.com/u/7985687?v=4&size=100" width="100px" height="100px" alt="Alexandre Desjardins"/><br /><sub><b>Alexandre Desjardins</b></sub></a><br /><a href="#ideas-jemag" title="Ideas, Planning, & Feedback">🤔</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/j-steinbach"><img src="https://avatars.githubusercontent.com/u/69524139?v=4&size=100" width="100px" height="100px" alt="J. Steinbach"/><br /><sub><b>J. Steinbach</b></sub></a><br /><a href="https://github.com/YousefHadder/markdown-plus.nvim/issues?q=author%3Aj-steinbach" title="Bug reports">🐛</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/ambaradan"><img src="https://avatars.githubusercontent.com/u/87865413?v=4&size=100" width="100px" height="100px" alt="ambaradan"/><br /><sub><b>ambaradan</b></sub></a><br /><a href="https://github.com/YousefHadder/markdown-plus.nvim/commits?author=ambaradan" title="Code">💻</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/webdavis"><img src="https://avatars.githubusercontent.com/u/23553256?v=4&size=100" width="100px" height="100px" alt="Stephen A. Davis"/><br /><sub><b>Stephen A. Davis</b></sub></a><br /><a href="#ideas-webdavis" title="Ideas, Planning, & Feedback">🤔</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://frejaroberts.io"><img src="https://avatars.githubusercontent.com/u/25723553?v=4&size=100" width="100px" height="100px" alt="Freja Roberts"/><br /><sub><b>Freja Roberts</b></sub></a><br /><a href="https://github.com/YousefHadder/markdown-plus.nvim/commits?author=ten3roberts" title="Code">💻</a> <a href="https://github.com/YousefHadder/markdown-plus.nvim/issues?q=author%3Aten3roberts" title="Bug reports">🐛</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/m2228"><img src="https://avatars.githubusercontent.com/u/138136132?v=4&size=100" width="100px" height="100px" alt="m2228"/><br /><sub><b>m2228</b></sub></a><br /><a href="https://github.com/YousefHadder/markdown-plus.nvim/issues?q=author%3Am2228" title="Bug reports">🐛</a> <a href="#ideas-m2228" title="Ideas, Planning, & Feedback">🤔</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/bmarden"><img src="https://avatars.githubusercontent.com/u/36089218?v=4&size=100" width="100px" height="100px" alt="Ben Marden"/><br /><sub><b>Ben Marden</b></sub></a><br /><a href="#ideas-bmarden" title="Ideas, Planning, & Feedback">🤔</a></td>
    </tr>
    <tr>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/jototland"><img src="https://avatars.githubusercontent.com/u/13568702?v=4&size=100" width="100px" height="100px" alt="jototland"/><br /><sub><b>jototland</b></sub></a><br /><a href="https://github.com/YousefHadder/markdown-plus.nvim/issues?q=author%3Ajototland" title="Bug reports">🐛</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/edvinsyk"><img src="https://avatars.githubusercontent.com/u/65397052?v=4&size=100" width="100px" height="100px" alt="edvinsyk"/><br /><sub><b>edvinsyk</b></sub></a><br /><a href="#ideas-edvinsyk" title="Ideas, Planning, & Feedback">🤔</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/vchernetskyi993"><img src="https://avatars.githubusercontent.com/u/36628451?v=4&size=100" width="100px" height="100px" alt="Vsevolod"/><br /><sub><b>Vsevolod</b></sub></a><br /><a href="https://github.com/YousefHadder/markdown-plus.nvim/issues?q=author%3Avchernetskyi993" title="Bug reports">🐛</a> <a href="https://github.com/YousefHadder/markdown-plus.nvim/commits?author=vchernetskyi993" title="Code">💻</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/nkahe"><img src="https://avatars.githubusercontent.com/u/12832691?v=4&size=100" width="100px" height="100px" alt="Henri K."/><br /><sub><b>Henri K.</b></sub></a><br /><a href="#ideas-nkahe" title="Ideas, Planning, & Feedback">🤔</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/ArnallJM"><img src="https://avatars.githubusercontent.com/u/53935011?v=4&size=100" width="100px" height="100px" alt="ArnallJM"/><br /><sub><b>ArnallJM</b></sub></a><br /><a href="#ideas-ArnallJM" title="Ideas, Planning, & Feedback">🤔</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/One-In-Dark"><img src="https://avatars.githubusercontent.com/u/61355140?v=4&size=100" width="100px" height="100px" alt="One-In-Dark"/><br /><sub><b>One-In-Dark</b></sub></a><br /><a href="https://github.com/YousefHadder/markdown-plus.nvim/issues?q=author%3AOne-In-Dark" title="Bug reports">🐛</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/Necrom4"><img src="https://avatars.githubusercontent.com/u/162458559?v=4&size=100" width="100px" height="100px" alt="Diogo Pombeiro"/><br /><sub><b>Diogo Pombeiro</b></sub></a><br /><a href="https://github.com/YousefHadder/markdown-plus.nvim/commits?author=Necrom4" title="Code">💻</a></td>
    </tr>
    <tr>
      <td align="center" valign="top" width="14.28%"><a href="http://ncrespo.com"><img src="https://avatars.githubusercontent.com/u/122305393?v=4&size=100" width="100px" height="100px" alt="Nicolas Crespo"/><br /><sub><b>Nicolas Crespo</b></sub></a><br /><a href="https://github.com/YousefHadder/markdown-plus.nvim/issues?q=author%3An-crespo" title="Bug reports">🐛</a> <a href="https://github.com/YousefHadder/markdown-plus.nvim/commits?author=n-crespo" title="Code">💻</a></td>
    </tr>
  </tbody>
</table>

<!-- markdownlint-restore -->
<!-- prettier-ignore-end -->

<!-- ALL-CONTRIBUTORS-LIST:END -->

This project follows the [all-contributors](https://github.com/all-contributors/all-contributors) specification. Contributions of any kind welcome!
