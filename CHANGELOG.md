# Changelog

All notable changes to markdown-plus.nvim will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.3.0](https://github.com/YousefHadder/markdown-plus.nvim/compare/v2.2.0...v2.3.0) (2026-12-22)


### Features

* **list:** add configurable checkbox state cycling ([#451](https://github.com/YousefHadder/markdown-plus.nvim/issues/451)) ([34e4850](https://github.com/YousefHadder/markdown-plus.nvim/commit/34e485087c9911e93f34d8a2e991afa7735141ba))
* **list:** add parent/child checkbox sync ([#450](https://github.com/YousefHadder/markdown-plus.nvim/issues/450)) ([095954f](https://github.com/YousefHadder/markdown-plus.nvim/commit/095954f209837a4588f6beacae9311c54419778c))


### Bug Fixes

* **ci:** repair agentic workflow publishing provenance ([#443](https://github.com/YousefHadder/markdown-plus.nvim/issues/443)) ([442ea26](https://github.com/YousefHadder/markdown-plus.nvim/commit/442ea26f65644866b9a943e0956df9c08945dc99))
* **ci:** replace privileged bot workflow checks ([#457](https://github.com/YousefHadder/markdown-plus.nvim/issues/457)) ([1cfa49d](https://github.com/YousefHadder/markdown-plus.nvim/commit/1cfa49d408b451d4fd900e288197755b673a6290))
* **ci:** restrict workflow token permissions ([#458](https://github.com/YousefHadder/markdown-plus.nvim/issues/458)) ([17846fa](https://github.com/YousefHadder/markdown-plus.nvim/commit/17846fa0c535a0be38c40b1eb49d1617c6cc8811))
* **ci:** run PR title validation on pull requests ([#478](https://github.com/YousefHadder/markdown-plus.nvim/issues/478)) ([5238011](https://github.com/YousefHadder/markdown-plus.nvim/commit/523801137e727abc4cdc791c403fe4108aefb280))
* **config:** honor module-level enabled flags ([7a1fa0d](https://github.com/YousefHadder/markdown-plus.nvim/commit/7a1fa0d8ea5c62dbf528dd2df0e4f06cc3f6494b))
* **dialogs:** keep delayed dialog edits in the source buffer ([#431](https://github.com/YousefHadder/markdown-plus.nvim/issues/431)) ([222b855](https://github.com/YousefHadder/markdown-plus.nvim/commit/222b855424b882a89beb59abc929552dbab3d6b4))
* **headers:** preserve foreign TOC commands ([#436](https://github.com/YousefHadder/markdown-plus.nvim/issues/436)) ([7d13d8d](https://github.com/YousefHadder/markdown-plus.nvim/commit/7d13d8da9e8c59b50de84027786a66f269212c24))
* **interop:** preserve Vimscript expression mapping key encoding ([#442](https://github.com/YousefHadder/markdown-plus.nvim/issues/442)) ([3876408](https://github.com/YousefHadder/markdown-plus.nvim/commit/38764088ba038086d6d57538bd7c1158dde0713d))
* **interop:** preserve Vimscript fallback backslashes ([#446](https://github.com/YousefHadder/markdown-plus.nvim/issues/446)) ([7cec6f3](https://github.com/YousefHadder/markdown-plus.nvim/commit/7cec6f301e170a44416424af3e2c46c512b7a218))
* **lifecycle:** release owned state on filetype changes ([94dff13](https://github.com/YousefHadder/markdown-plus.nvim/commit/94dff1354d9a37051e0ca7b53ee0863165b70080))
* **links:** avoid quadratic metadata scans ([#464](https://github.com/YousefHadder/markdown-plus.nvim/issues/464)) ([094c19f](https://github.com/YousefHadder/markdown-plus.nvim/commit/094c19fb4b59a90f4ac9ec6bf9363b8e589f8768))
* **links:** bound remote fetch resources ([#459](https://github.com/YousefHadder/markdown-plus.nvim/issues/459)) ([69b15b3](https://github.com/YousefHadder/markdown-plus.nvim/commit/69b15b3b9dc4de4d50387eaba728be381f17d13b))
* **links:** disable smart-paste decompression ([#468](https://github.com/YousefHadder/markdown-plus.nvim/issues/468)) ([adc748e](https://github.com/YousefHadder/markdown-plus.nvim/commit/adc748e32a0be1267e04e8dd5377079cb866bb71))
* **links:** escape smart-paste titles ([#466](https://github.com/YousefHadder/markdown-plus.nvim/issues/466)) ([316a13b](https://github.com/YousefHadder/markdown-plus.nvim/commit/316a13ba976b3430869dc85f6a533ae5de94bee5))
* **links:** harden smart paste destination validation ([#463](https://github.com/YousefHadder/markdown-plus.nvim/issues/463)) ([6d4bea0](https://github.com/YousefHadder/markdown-plus.nvim/commit/6d4bea020f92fb57ec46a33a9f4c1b250494681e))
* **links:** preserve edits during pending smart paste ([#435](https://github.com/YousefHadder/markdown-plus.nvim/issues/435)) ([bc020f6](https://github.com/YousefHadder/markdown-plus.nvim/commit/bc020f638bed5963dab1ce01fe7923f46e0835f9))
* **list:** indent nested items to the parent's content column ([#472](https://github.com/YousefHadder/markdown-plus.nvim/issues/472)) ([12fa83a](https://github.com/YousefHadder/markdown-plus.nvim/commit/12fa83a91a20c607900468f4449e59f869093496))
* **list:** preserve undo ownership and list continuation ([#415](https://github.com/YousefHadder/markdown-plus.nvim/issues/415)) ([56e729a](https://github.com/YousefHadder/markdown-plus.nvim/commit/56e729a84dba041cb2c72e7fd54a8dd55def32ac))
* **table:** preserve escaped pipes when formatting ([#427](https://github.com/YousefHadder/markdown-plus.nvim/issues/427)) ([ea8d7f9](https://github.com/YousefHadder/markdown-plus.nvim/commit/ea8d7f9b3193007200e6681cb42693ea984a86ce))
* **table:** preserve terminal backslashes when parsing ([#429](https://github.com/YousefHadder/markdown-plus.nvim/issues/429)) ([8cf6c89](https://github.com/YousefHadder/markdown-plus.nvim/commit/8cf6c899cb1de225ba33574b9ffe2314be998670))
* **table:** reject stale cell editor saves ([#430](https://github.com/YousefHadder/markdown-plus.nvim/issues/430)) ([1e587d8](https://github.com/YousefHadder/markdown-plus.nvim/commit/1e587d862a8a2b8ac54fa35871ccc411cfccb66d))
* **workflows:** clarify noop must be an actual tool invocation ([#413](https://github.com/YousefHadder/markdown-plus.nvim/issues/413)) ([bec4a74](https://github.com/YousefHadder/markdown-plus.nvim/commit/bec4a74aba36b2b325fe66a4236cd5278ebf30c6))
* **workflows:** exclude agentic-workflows failure issues from skip-if-match ([#408](https://github.com/YousefHadder/markdown-plus.nvim/issues/408)) ([03008ad](https://github.com/YousefHadder/markdown-plus.nvim/commit/03008ad1cb6f1f5a675f3822a84b54b6833d0898))
* **workflows:** repair gh-aw agentic workflow failures ([#404](https://github.com/YousefHadder/markdown-plus.nvim/issues/404)) ([949b93c](https://github.com/YousefHadder/markdown-plus.nvim/commit/949b93ca018f01f81fdb17741c0a6d599489af71))

## [2.2.0](https://github.com/YousefHadder/markdown-plus.nvim/compare/v2.1.0...v2.2.0) (2026-08-23)


### Features

* **list:** add in_list_context API and defer &lt;A-CR&gt;; document keymap interop ([#376](https://github.com/YousefHadder/markdown-plus.nvim/issues/376)) ([#384](https://github.com/YousefHadder/markdown-plus.nvim/issues/384)) ([0006e35](https://github.com/YousefHadder/markdown-plus.nvim/commit/0006e355e12a51067fd6834dfcd4e766c84ecd6e))


### Bug Fixes

* **list:** defer &lt;BS&gt; to existing mappings via keymap fallback ([#376](https://github.com/YousefHadder/markdown-plus.nvim/issues/376)) ([#381](https://github.com/YousefHadder/markdown-plus.nvim/issues/381)) ([fab1a0f](https://github.com/YousefHadder/markdown-plus.nvim/commit/fab1a0fc8ec5f4020b8a4f8b95a197b8c0840a9f))
* **list:** defer &lt;CR&gt;/&lt;Tab&gt;/&lt;S-Tab&gt; and code-block keys to existing mappings ([#376](https://github.com/YousefHadder/markdown-plus.nvim/issues/376)) ([#382](https://github.com/YousefHadder/markdown-plus.nvim/issues/382)) ([cd44954](https://github.com/YousefHadder/markdown-plus.nvim/commit/cd449544602e790ca237d96e51b0c7783cf68ec5))
* **list:** defer normal-mode o/O to existing mappings with count support ([#376](https://github.com/YousefHadder/markdown-plus.nvim/issues/376)) ([#383](https://github.com/YousefHadder/markdown-plus.nvim/issues/383)) ([2ad745b](https://github.com/YousefHadder/markdown-plus.nvim/commit/2ad745b256fc05009726672db4f35843462d2615))
* **list:** parse empty checkbox items at end of line ([#387](https://github.com/YousefHadder/markdown-plus.nvim/issues/387)) ([#390](https://github.com/YousefHadder/markdown-plus.nvim/issues/390)) ([a8cf8c3](https://github.com/YousefHadder/markdown-plus.nvim/commit/a8cf8c388ed0163ef8c73c621109d2f20332aa46))
* **table:** defer insert-mode navigation to existing mappings via keymap fallback ([#376](https://github.com/YousefHadder/markdown-plus.nvim/issues/376)) ([#388](https://github.com/YousefHadder/markdown-plus.nvim/issues/388)) ([baf5007](https://github.com/YousefHadder/markdown-plus.nvim/commit/baf50075b8d4c08a1e2f484cc3a9090bc6e837ef))
* **table:** land cursor at start of empty cells when navigating ([#398](https://github.com/YousefHadder/markdown-plus.nvim/issues/398)) ([c6d727b](https://github.com/YousefHadder/markdown-plus.nvim/commit/c6d727bae6cf0cb4c716ef3604164cba32417a15))

## [2.1.0](https://github.com/YousefHadder/markdown-plus.nvim/compare/v2.0.1...v2.1.0) (2026-06-18)


### Features

* **ci:** add contributor recognition workflow ([#305](https://github.com/YousefHadder/markdown-plus.nvim/issues/305)) ([d4cede5](https://github.com/YousefHadder/markdown-plus.nvim/commit/d4cede52616a5a1b3a90f886d8c2a8da39a5325d))
* **list:** add configurable marker-to-content whitespace ([#365](https://github.com/YousefHadder/markdown-plus.nvim/issues/365)) ([#367](https://github.com/YousefHadder/markdown-plus.nvim/issues/367)) ([4bce1e7](https://github.com/YousefHadder/markdown-plus.nvim/commit/4bce1e75eb6ce3dc51ee95e785e0093ae199d55c))
* **list:** add toggle-list type picker ([#346](https://github.com/YousefHadder/markdown-plus.nvim/issues/346)) ([c47febb](https://github.com/YousefHadder/markdown-plus.nvim/commit/c47febb1d5085d9403d2fa8283a2836367513e90))
* **table:** add floating cell editor popup ([#332](https://github.com/YousefHadder/markdown-plus.nvim/issues/332)) ([93a63a9](https://github.com/YousefHadder/markdown-plus.nvim/commit/93a63a933dbff1f34589ee8d442052f1ab835330))
* **table:** add insert/wrap/unwrap break commands ([#331](https://github.com/YousefHadder/markdown-plus.nvim/issues/331)) ([7c20b1b](https://github.com/YousefHadder/markdown-plus.nvim/commit/7c20b1ba51c5e62d73cd67fc1ff86df5fade20ad))
* **table:** add opt-in auto-wrap on format ([#334](https://github.com/YousefHadder/markdown-plus.nvim/issues/334)) ([ffd156b](https://github.com/YousefHadder/markdown-plus.nvim/commit/ffd156b1ffab8547390bf6ca641ae42cf5f286d8))
* **table:** add segment-aware column width mode for &lt;br&gt; cells ([#330](https://github.com/YousefHadder/markdown-plus.nvim/issues/330)) ([b87a0f6](https://github.com/YousefHadder/markdown-plus.nvim/commit/b87a0f69ce7ac347b6c51e3a101ded45e9323f36))


### Bug Fixes

* **ci:** improve contributor recognition detection ([#307](https://github.com/YousefHadder/markdown-plus.nvim/issues/307)) ([502d17f](https://github.com/YousefHadder/markdown-plus.nvim/commit/502d17fc2c1df4f05e9db1f8c03451305b32acc2))
* **keymaps:** shorten keymap descriptions ([#303](https://github.com/YousefHadder/markdown-plus.nvim/issues/303)) ([b320c8d](https://github.com/YousefHadder/markdown-plus.nvim/commit/b320c8d81761daa5b3bdb68772878be1299c7284))
* **list:** omit renumbering in non-modifiable buffers ([#309](https://github.com/YousefHadder/markdown-plus.nvim/issues/309)) ([#310](https://github.com/YousefHadder/markdown-plus.nvim/issues/310)) ([1cf2594](https://github.com/YousefHadder/markdown-plus.nvim/commit/1cf259456c74d9a01ccd8bb528b930ef2dcb3cc1))
* tighten contributor recognition prompt ([#306](https://github.com/YousefHadder/markdown-plus.nvim/issues/306)) ([5b18ea5](https://github.com/YousefHadder/markdown-plus.nvim/commit/5b18ea528c2b8b1c6514a652acf5577ff1541971))
* **wiki:** recompile wiki-updater with gh-aw v0.72.1 to match repo ([#351](https://github.com/YousefHadder/markdown-plus.nvim/issues/351)) ([1126b22](https://github.com/YousefHadder/markdown-plus.nvim/commit/1126b22be90c58e1375193cc0608e88d43621c48))
* **workflows:** drop invalid developer.instructions agent from daily-file-diet ([9481610](https://github.com/YousefHadder/markdown-plus.nvim/commit/948161004bd26cfffac463f22da22a8453c927bc))

## [2.0.1](https://github.com/YousefHadder/markdown-plus.nvim/compare/v2.0.0...v2.0.1) (2026-04-14)


### Bug Fixes

* **config:** align timeout range descriptions with validator ([#259](https://github.com/YousefHadder/markdown-plus.nvim/issues/259)) ([c65df5a](https://github.com/YousefHadder/markdown-plus.nvim/commit/c65df5a1feead4dca7c46626bb7fbd220c4bda83))
* **list:** handle outdent when indent is less than shiftwidth ([#248](https://github.com/YousefHadder/markdown-plus.nvim/issues/248)) ([447b963](https://github.com/YousefHadder/markdown-plus.nvim/commit/447b96310a49a94eea61dcaf181e4f30baa0cc34))
* **list:** require trailing space for list marker recognition ([#285](https://github.com/YousefHadder/markdown-plus.nvim/issues/285)) ([3ace747](https://github.com/YousefHadder/markdown-plus.nvim/commit/3ace747682b36675e4954429fccf49721237e218))
* **smart paste:** harden smart paste redirects, add teardown lifecycle, and fix toc anchor collisions ([#277](https://github.com/YousefHadder/markdown-plus.nvim/issues/277)) ([0c9ff39](https://github.com/YousefHadder/markdown-plus.nvim/commit/0c9ff39e1e92ba966c1af07b81fd1f233e4e31b4))


### Performance Improvements

* **keymaps:** skip redundant &lt;Plug&gt; re-registration across buffers ([#272](https://github.com/YousefHadder/markdown-plus.nvim/issues/272)) ([7fd942c](https://github.com/YousefHadder/markdown-plus.nvim/commit/7fd942ca68c9c7534eb6393571a611e91462bd92))

## [2.0.0](https://github.com/YousefHadder/markdown-plus.nvim/compare/v1.11.0...v2.0.0) (2026-03-08)


### ⚠ BREAKING CHANGES

* **release:** merge v2.0 into main ([#246](https://github.com/YousefHadder/markdown-plus.nvim/issues/246))

### Features

* **ci:** add agentic workflow code-simplifier ([#222](https://github.com/YousefHadder/markdown-plus.nvim/issues/222)) ([d4d836b](https://github.com/YousefHadder/markdown-plus.nvim/commit/d4d836b73f27b2056b7f0ea41acba05c05e0d48f))
* **ci:** add agentic workflow config-sync-checker ([#224](https://github.com/YousefHadder/markdown-plus.nvim/issues/224)) ([a6803f8](https://github.com/YousefHadder/markdown-plus.nvim/commit/a6803f89dd0e62a1fed0027247d8ff2b5c262d31))
* **ci:** add agentic workflow daily-doc-updater ([#218](https://github.com/YousefHadder/markdown-plus.nvim/issues/218)) ([3cfd7b5](https://github.com/YousefHadder/markdown-plus.nvim/commit/3cfd7b505e35e7f72369417b4a31fc84369ef763))
* **ci:** add daily-file-diet and semantic-function-refactor agentic workflows ([e337361](https://github.com/YousefHadder/markdown-plus.nvim/commit/e3373610782b48a163251a7635a82528cc563411))


### Bug Fixes

* **ci:** close verification gaps in code-simplifier agentic workflow ([#225](https://github.com/YousefHadder/markdown-plus.nvim/issues/225)) ([376c3f2](https://github.com/YousefHadder/markdown-plus.nvim/commit/376c3f295683b886494b053c03f2dad64ed88c70))
* **ci:** harden daily-doc-updater workflow guardrails ([#220](https://github.com/YousefHadder/markdown-plus.nvim/issues/220)) ([25c3f1a](https://github.com/YousefHadder/markdown-plus.nvim/commit/25c3f1a1953a22311164ad039544d2a0f47a431d))
* **ci:** use copilot engine for file-diet and refactor workflows ([76a4d44](https://github.com/YousefHadder/markdown-plus.nvim/commit/76a4d443d420d863cddc2b8fcd02f1f4b69fc794))
* **list:** skip fenced code blocks in ordered list renumbering ([#214](https://github.com/YousefHadder/markdown-plus.nvim/issues/214)) ([752e7d6](https://github.com/YousefHadder/markdown-plus.nvim/commit/752e7d66c223892c509906c5ebe3a88e2069ae97))


### Miscellaneous Chores

* **release:** merge v2.0 into main ([#246](https://github.com/YousefHadder/markdown-plus.nvim/issues/246)) ([91f571a](https://github.com/YousefHadder/markdown-plus.nvim/commit/91f571a6043acee078ed4eb4a41632badefaaa19))

## [2.0.0] - Unreleased

### Breaking Changes

- Require explicit `require("markdown-plus").setup(opts)` configuration (deprecated auto-setup path removed).
- Default keymap leader namespace migrates from `<Leader>` to `<LocalLeader>`.

## [1.11.0](https://github.com/YousefHadder/markdown-plus.nvim/compare/v1.10.0...v1.11.0) (2026-02-24)


### Features

* **ci:** add agentic workflow daily-repo-status ([#210](https://github.com/YousefHadder/markdown-plus.nvim/issues/210)) ([e46bf8b](https://github.com/YousefHadder/markdown-plus.nvim/commit/e46bf8b0b8bd36360242c3a69647142be64dbcfd))
* **health:** add treesitter markdown parser check ([#207](https://github.com/YousefHadder/markdown-plus.nvim/issues/207)) ([9a75a71](https://github.com/YousefHadder/markdown-plus.nvim/commit/9a75a71b9632d2f26093fd820f9631848ff2e27a))
* **links:** add smart paste feature ([fde03fc](https://github.com/YousefHadder/markdown-plus.nvim/commit/fde03fc3ed118c37c4d6b5c4c3f4822e71a62d88))
* **list:** add checkbox completion timestamps ([b214b65](https://github.com/YousefHadder/markdown-plus.nvim/commit/b214b65468d326b02bb6a9293ec477cc028350d6)), closes [#186](https://github.com/YousefHadder/markdown-plus.nvim/issues/186)
* **treesitter:** treesitter based markdown parsing ([#201](https://github.com/YousefHadder/markdown-plus.nvim/issues/201)) ([aa22848](https://github.com/YousefHadder/markdown-plus.nvim/commit/aa22848804cf42a6e0bf37091ae9e00b53681801))


### Bug Fixes

* **code blocks:** prevent list indent and list utils from firing inside code blocks ([#193](https://github.com/YousefHadder/markdown-plus.nvim/issues/193)) ([b2b1910](https://github.com/YousefHadder/markdown-plus.nvim/commit/b2b1910363a38d58b7d20f7c3518289a9bf66451))
* **config:** respect keymaps.enabled for table keymaps ([#203](https://github.com/YousefHadder/markdown-plus.nvim/issues/203)) ([52fbde4](https://github.com/YousefHadder/markdown-plus.nvim/commit/52fbde419a60ed1588d946ca543ed5742db57db9))
* **docs:** correct CI badge link in README ([#205](https://github.com/YousefHadder/markdown-plus.nvim/issues/205)) ([74d1fb4](https://github.com/YousefHadder/markdown-plus.nvim/commit/74d1fb4517a97fc584cf0bf6c8541e78e5d947b6))
* **footnotes:** add nil check in goto_definition navigation ([#208](https://github.com/YousefHadder/markdown-plus.nvim/issues/208)) ([438ea47](https://github.com/YousefHadder/markdown-plus.nvim/commit/438ea474f8f12993244c195b883dc1924a709086))
* **lists:** tabs handling to use default neovim tab handling ([#198](https://github.com/YousefHadder/markdown-plus.nvim/issues/198)) ([1a06bd8](https://github.com/YousefHadder/markdown-plus.nvim/commit/1a06bd88fc94a7333cd8cfd829774f868d85e310))

## [1.10.0](https://github.com/YousefHadder/markdown-plus.nvim/compare/v1.9.1...v1.10.0) (2025-12-25)


### Features

* **format:** add highlight and underline support ([#156](https://github.com/YousefHadder/markdown-plus.nvim/issues/156)) ([c7c9357](https://github.com/YousefHadder/markdown-plus.nvim/commit/c7c9357e1092df804b822e8ebd119bdd57cffc70))
* **format:** add smart format toggle with treesitter detection ([#158](https://github.com/YousefHadder/markdown-plus.nvim/issues/158)) ([ef2ba09](https://github.com/YousefHadder/markdown-plus.nvim/commit/ef2ba096bf9799360ee204576dfb23b0bd607cb4))


### Bug Fixes

* add jump list entries for footnote navigation ([#148](https://github.com/YousefHadder/markdown-plus.nvim/issues/148)) ([9903fd4](https://github.com/YousefHadder/markdown-plus.nvim/commit/9903fd47c2ca4e47cd2eff2cc54b13f618349953))
* **config:** replace vim.defer_fn with FileType autocmd for proper lazy loading ([dd035bd](https://github.com/YousefHadder/markdown-plus.nvim/commit/dd035bd0fe58ea613aaa8ca9d8e5b82afb4c2d51))
* **format:** strip same-type inner formatting when toggling on visual selection ([#166](https://github.com/YousefHadder/markdown-plus.nvim/issues/166)) ([8bee4c4](https://github.com/YousefHadder/markdown-plus.nvim/commit/8bee4c4ed20f9b00415cbe5ab443bd69681fccea))
* **mapping:** table nav mapping ([#153](https://github.com/YousefHadder/markdown-plus.nvim/issues/153)) ([2f55299](https://github.com/YousefHadder/markdown-plus.nvim/commit/2f5529983a5ad0513124b624456941bb36769299))
* **multibyte:** handle utf-8 multibyte characters in text manipulation operations ([#146](https://github.com/YousefHadder/markdown-plus.nvim/issues/146)) ([7fc2f32](https://github.com/YousefHadder/markdown-plus.nvim/commit/7fc2f32ebc7345e7d502b6e5097d7f284ab4dd13))
* replace vim.defer_fn with FileType autocmd for proper lazy loading ([833eebb](https://github.com/YousefHadder/markdown-plus.nvim/commit/833eebb2d32f0ea903586c376ff06ba8f48b16c6))

## [1.9.1](https://github.com/YousefHadder/markdown-plus.nvim/compare/v1.9.0...v1.9.1) (2025-11-28)


### Bug Fixes

* **footnotes:** add reference only when inserting existing footnote ID ([#137](https://github.com/YousefHadder/markdown-plus.nvim/issues/137)) ([8ba242b](https://github.com/YousefHadder/markdown-plus.nvim/commit/8ba242b941ec6233d351ac3ec1f529f7df9f67b8))
* **list:** parse empty list items without trailing space ([#140](https://github.com/YousefHadder/markdown-plus.nvim/issues/140)) ([e151f19](https://github.com/YousefHadder/markdown-plus.nvim/commit/e151f19a203b427e7a443a7a38247e676221a2e8))
* **list:** separate lists by marker type per CommonMark spec ([#139](https://github.com/YousefHadder/markdown-plus.nvim/issues/139)) ([d3e139b](https://github.com/YousefHadder/markdown-plus.nvim/commit/d3e139b8ebe76aa8f02d5afc850ce9a0df274cd0))

## [1.9.0](https://github.com/YousefHadder/markdown-plus.nvim/compare/v1.8.0...v1.9.0) (2025-11-27)


### Features

* add comprehensive image link support ([#117](https://github.com/YousefHadder/markdown-plus.nvim/issues/117)) ([#123](https://github.com/YousefHadder/markdown-plus.nvim/issues/123)) ([6507297](https://github.com/YousefHadder/markdown-plus.nvim/commit/6507297dcbbd9e5ea5be49449629a7cdbb0d5a4e))
* **callouts:** add github flavored markdown callouts support ([#121](https://github.com/YousefHadder/markdown-plus.nvim/issues/121)) ([a6ff424](https://github.com/YousefHadder/markdown-plus.nvim/commit/a6ff4249e83f08317a3fdd6335d463a4a9d7b541))
* **footnotes:** add comprehensive footnotes support ([#135](https://github.com/YousefHadder/markdown-plus.nvim/issues/135)) ([a18473f](https://github.com/YousefHadder/markdown-plus.nvim/commit/a18473f19f5c635b1c6be39b0bf16349f0e40694))
* **format:** add dot-repeat support for normal mode formatting actions ([#132](https://github.com/YousefHadder/markdown-plus.nvim/issues/132)) ([300abe9](https://github.com/YousefHadder/markdown-plus.nvim/commit/300abe94983fbd46018d4f3283953f7185e1e740))


### Bug Fixes

* **bug:** basic lazy-loading setup ([#128](https://github.com/YousefHadder/markdown-plus.nvim/issues/128)) ([35c977e](https://github.com/YousefHadder/markdown-plus.nvim/commit/35c977ef2f6c1ca1c988782869d97d1b788792de))
* **bug:** correct multi-byte character handling in get_visual_selection ([#126](https://github.com/YousefHadder/markdown-plus.nvim/issues/126)) ([0b74213](https://github.com/YousefHadder/markdown-plus.nvim/commit/0b74213f846f9c3bd72aa40eacd5626b6b55be7e))
* **format:** use global operatorfunc instead of buffer-local ([#133](https://github.com/YousefHadder/markdown-plus.nvim/issues/133)) ([8d97fc8](https://github.com/YousefHadder/markdown-plus.nvim/commit/8d97fc89af60f6a4e6f4b40a3c5d61f3c50831e1))

## [1.8.0](https://github.com/YousefHadder/markdown-plus.nvim/compare/v1.7.1...v1.8.0) (2025-11-09)


### Features

* **tables:** add phase 2 table features ([#114](https://github.com/YousefHadder/markdown-plus.nvim/issues/114)) ([2924405](https://github.com/YousefHadder/markdown-plus.nvim/commit/292440560154e896c36a12ddb88a85e4de6fbeac))

## [1.7.1](https://github.com/YousefHadder/markdown-plus.nvim/compare/v1.7.0...v1.7.1) (2025-11-07)


### Bug Fixes

* allow custom keymaps when disabled and fix list enter splitting at last char ([5748974](https://github.com/YousefHadder/markdown-plus.nvim/commit/57489741a1c5a0f65ed1ba96a8a16b901fac613b))
* **bug:** critical table bugs, add health check, and improve reference id handling ([e31d3a0](https://github.com/YousefHadder/markdown-plus.nvim/commit/e31d3a015a2e53655c135f305b6170c5ec8c7b6e))
* **bug:** custom keymaps and list enter splitting bugs ([f3ca2fd](https://github.com/YousefHadder/markdown-plus.nvim/commit/f3ca2fd6791b9ffdf8d891bc9893766e9ad15540))
* **bug:** list continuation line handling and refactor shared utilities ([51116c8](https://github.com/YousefHadder/markdown-plus.nvim/commit/51116c874f4795a6be5d8027320319cff7975ac9))
* **bug:** process unicode character properly ([968d132](https://github.com/YousefHadder/markdown-plus.nvim/commit/968d132f67f51450414862148af751c87c5a350e))
* critical table bugs, add health check, and improve reference ID handling ([6b8795c](https://github.com/YousefHadder/markdown-plus.nvim/commit/6b8795c907f9d819849cbeb62135738a99e31857))
* handle list continuation lines in renumbering and refactor shared utilities ([a198f62](https://github.com/YousefHadder/markdown-plus.nvim/commit/a198f62708998efc97879fc534651a2985e4ed44))
* **list:** continue lists when enter is pressed on indented continuation lines ([7d0d052](https://github.com/YousefHadder/markdown-plus.nvim/commit/7d0d05212aeb6a012fc0ae346f39c076ed11a957))
* **list:** continue lists when Enter is pressed on indented continuation lines ([90a3adc](https://github.com/YousefHadder/markdown-plus.nvim/commit/90a3adc29ba77cc20ca0daeb39941b88135ed077))
* process unicode character properly ([6ac2e81](https://github.com/YousefHadder/markdown-plus.nvim/commit/6ac2e811983c95b0a12b1d4abbdafc99e87a50dd))

## [1.7.0](https://github.com/YousefHadder/markdown-plus.nvim/compare/v1.6.0...v1.7.0) (2025-11-04)


### Features

* **table:** add insert mode cell navigation with Alt+hjkl and circular wrapping ([f9d8199](https://github.com/YousefHadder/markdown-plus.nvim/commit/f9d8199e818a27a900b14ccc46f27066a168c596))


### Bug Fixes

* **bug:** buffer-local keymap recreation and enhanced list content handling ([9799f35](https://github.com/YousefHadder/markdown-plus.nvim/commit/9799f35b74d5e1302f461caa880a25f340ad51de))
* TOC generation and window now respect initial_depth configuration ([5f35596](https://github.com/YousefHadder/markdown-plus.nvim/commit/5f355963ae7f4f2b112569b94104771b1c9163d1))
* TOC generation and window now respect initial_depth configuration ([36bcee7](https://github.com/YousefHadder/markdown-plus.nvim/commit/36bcee79e5841124ddc73c51e4d3162776beeecf))

## [1.6.0](https://github.com/YousefHadder/markdown-plus.nvim/compare/v1.5.1...v1.6.0) (2025-11-01)


### Features

* implement Phase 1 table support ([fed858e](https://github.com/YousefHadder/markdown-plus.nvim/commit/fed858ed34fb8cf2db741f3b00146c1ac9feebbc))
* Phase 1 Table Support - Complete Implementation ([78ab892](https://github.com/YousefHadder/markdown-plus.nvim/commit/78ab892f58135117fe8bae81fb76fb693135afd3))


### Bug Fixes

* address Copilot PR review comments ([71a4c26](https://github.com/YousefHadder/markdown-plus.nvim/commit/71a4c26f1cd5e718308d3727ff58b96de5b0e7f2))
* address PR review comments and critical bugs ([0b2a42a](https://github.com/YousefHadder/markdown-plus.nvim/commit/0b2a42a3028433e50c3f8c39210eab69c2c3f762))
* correct LuaRocks publication workflow ([ee7f149](https://github.com/YousefHadder/markdown-plus.nvim/commit/ee7f14932f1afe5c7c058d2f39e1ac66ea19cde9))
* correct LuaRocks publication workflow ([83aba4e](https://github.com/YousefHadder/markdown-plus.nvim/commit/83aba4e0bee5d9b5cf6c1aaa0b280c7a4edbde3c))
* correct row bounds validation and line calculation ([e9ece1c](https://github.com/YousefHadder/markdown-plus.nvim/commit/e9ece1c3b00b970b94e73af3829e9eba9d4827d0))
* correct separator width generation and row deletion validation ([2f9a49f](https://github.com/YousefHadder/markdown-plus.nvim/commit/2f9a49f83221eace02ddb297bc0c18086c393f63))
* replace hardcoded username with github.repository_owner ([690815c](https://github.com/YousefHadder/markdown-plus.nvim/commit/690815cadf4301d976da4530922147b2c3ed5d6f))

## [1.5.1](https://github.com/YousefHadder/markdown-plus.nvim/compare/v1.5.0...v1.5.1) (2025-10-30)


### Bug Fixes

* address final 2 unresolved PR comments ([3304632](https://github.com/YousefHadder/markdown-plus.nvim/commit/3304632d1fe57750bccbcf2185969159943012ee))
* address remaining PR review comments ([2a16266](https://github.com/YousefHadder/markdown-plus.nvim/commit/2a162660c22b20f53edbbffe7b3da3c6d27595aa))
* fix release-please file ([fe79a36](https://github.com/YousefHadder/markdown-plus.nvim/commit/fe79a3642b2c54d283e6787df01144122303ded2))
* improve input cancellation handling ([7f5724b](https://github.com/YousefHadder/markdown-plus.nvim/commit/7f5724b6fbc81e29f177232a9593743ef2585966))
* improve type annotations and cursor positioning ([570440b](https://github.com/YousefHadder/markdown-plus.nvim/commit/570440ba2fff3d17b2f6db292524aa50f49a3d36))
* invalid completion value error in utils.input() ([91bdb2c](https://github.com/YousefHadder/markdown-plus.nvim/commit/91bdb2c5fbc88e92dfea717c02a1b10998a2cd02))
* restore legacy TOC detection without HTML markers ([e7aefb0](https://github.com/YousefHadder/markdown-plus.nvim/commit/e7aefb0f565e73d46768e022fcba0281f3edf7ef))

## [1.5.0] - 2025-10-29

### Added

- **TOC Window**: Interactive Table of Contents window with fold/unfold navigation
  - Commands: `:Toc` (vertical), `:Toch` (horizontal), `:Toct` (tab)
  - Keymap: `<leader>hT` to toggle TOC window
  - Features:
    - Toggle on/off (no duplicate windows)
    - Progressive disclosure: shows H1-H2 initially, expand with `l` key
    - Fold/unfold: `l` to expand, `h` to collapse or jump to parent
    - Jump to headers: press `<Enter>` on any header
    - Help popup: press `?` for keyboard shortcuts
    - Syntax highlighting: color-coded headers by level (H1-H6)
    - Visual markers: `▶` (collapsed), `▼` (expanded)
    - Auto-sizing: window adapts to content width
    - Status line: shows available commands
  - Configuration: `toc.initial_depth` to set initial display depth (default: 2)
  - `<Plug>` mapping: `<Plug>(MarkdownPlusOpenTocWindow)` for custom keymap
- **Code Block Conversion**: Added support for converting selected rows to code blocks in markdown.
  - Convert visual selection to code block with `<leader>mw` in visual mode.
  - `<Plug>` mapping: `<Plug>(MarkdownPlusCodeBlock)` for custom keymap configuration.
  - Prompts for code block language, with a configurable default language.
- **List Management**: Checkbox toggle functionality in normal, visual, and insert modes
  - `<leader>mx` in normal mode to toggle checkbox on current line
  - `<leader>mx` in visual mode to toggle checkboxes in selection
  - `<C-t>` in insert mode to toggle checkbox without leaving insert mode
  - Automatically adds `[ ]` checkbox to regular list items
  - Toggles between unchecked `[ ]` and checked `[x]` states
  - Works with all list types: unordered, ordered, letter-based, and parenthesized variants
- Comprehensive test suite with 32 new tests for checkbox functionality

### Fixed
- **Format toggling**: Fixed visual line mode (`V`) formatting to apply to entire selected lines instead of just the word at cursor position
  - When using `V` to select entire lines, formatting now correctly wraps the full line content
  - Properly detects line-wise visual mode and adjusts column positions to span from start to end of lines
  - Works with all formatting types: bold, italic, strikethrough, code, and clear formatting

---

## [1.4.1] - 2025-10-27

### Added

- Improved release workflow with automated PR creation and auto-merge
- Pre-release verification step to ensure tests, linting, and formatting pass before creating releases
- Rollback mechanism for failed releases
- Enhanced release notes with installation instructions for multiple package managers

### Changed

- Refactored release workflow into reusable scripts in `scripts/` directory
- Upgraded to StyLua GitHub Action for better caching and reliability
- Improved LuaRocks workflow with better error handling and validation

### Fixed

- Fixed secret accessibility issues in GitHub Actions conditionals
- Improved temporary file cleanup in workflows
- Enhanced security with checksum verification for downloaded binaries
- **List renumbering**: Fixed nested and blank-line-separated ordered list renumbering
  - Nested lists now correctly restart numbering when returning to parent level (e.g., `1. A → 1. B, 2. C → 2. D → 1. E, 2. F` instead of `3. E, 4. F`)
  - Blank lines now properly separate lists into distinct groups that restart numbering
  - Applies to all ordered list types: numbered (`1.`, `2.`), letter-based (`a.`, `A.`), and parenthesized variants (`1)`, `a)`)
  - Works at any nesting depth

---

## [1.4.0] - 2025-10-25

### Added

- **Quotes Management**: Added support for toggling blockquotes in markdown
  - Toggle blockquote on current line with `<leader>mq` in normal mode
  - Toggle blockquote on selected lines in visual mode with `<leader>mq`
  - `<Plug>` mapping: `<Plug>(MarkdownPlusToggleQuote)` for custom keymap configuration
  - Smart handling of existing blockquotes

- **Additional list types support**:
  - Letter-based lists: `a.`, `b.`, `c.`, ... `z.` (lowercase)
  - Letter-based lists: `A.`, `B.`, `C.`, ... `Z.` (uppercase)
  - Parenthesized ordered lists: `1)`, `2)`, `3)`
  - Parenthesized letter lists: `a)`, `b)`, `c)` and `A)`, `B)`, `C)`
  - All new list types support auto-continuation, indentation, renumbering, and checkboxes
  - Single-letter support with wraparound (z→a, Z→A)

### Changed

- **List module refactoring**:
  - Pattern-driven architecture with `PATTERN_CONFIG` table
  - Extracted helper functions: `get_next_marker()`, `get_previous_marker()`, `extract_list_content()`
  - Reduced code size from 878 to 763 lines (13% reduction)
  - Simplified `parse_list_line()` from ~170 lines to ~30 lines
  - Added module-level constants for delimiters

### Fixed

- Invalid pattern capture error when indenting parenthesized lists
- Tab/Shift-Tab now work correctly with all list types including parenthesized variants
- 'O' command (insert above) now correctly calculates markers for letter-based lists

---

## [1.3.1] - 2025-10-25

### Fixed

- **Visual mode selection issue**: Fixed error when formatting text on first visual selection
  - Implemented workaround for Neovim's visual mode marks (`'<` and `'>`) not updating until after exiting visual mode
  - Now uses `vim.fn.getpos('v')` and `vim.fn.getpos('.')` when in active visual mode
  - Falls back to marks when called after visual mode for compatibility
  - Added position normalization to handle backward selections (right-to-left, bottom-to-top)
  - Added visual selection restoration with `gv` to keep selection active after formatting
  - Added range validation to prevent API crashes with helpful error messages
  - Formatting now works correctly on the first selection without needing to reselect text
  - Expanded test coverage with 4 new visual mode selection tests (27 format tests total)

---

## [1.3.0] - 2025-10-23

### Added

- **vim.g configuration support**: Plugin can now be configured via `vim.g.markdown_plus` (table or function)
  - Supports both Lua and Vimscript configuration
  - Allows dynamic configuration via function
  - Merges with `setup()` configuration (setup takes precedence)
  - Full validation applies to vim.g config same as setup()
- **LuaRocks distribution**: Plugin now available via LuaRocks package manager
  - Created rockspec files (scm-1 and versioned)
  - Added LuaRocks installation instructions to README
  - Simplified installation without plugin manager
- Added `filetypes` field to configuration validation
- Comprehensive vim.g documentation in README and vimdoc

### Changed

- Configuration priority: Default < vim.g < setup() parameter
- Enhanced type annotations for configuration system
- Updated installation documentation with LuaRocks method

## [1.2.0] - 2025-01-20

### Added

- Complete test coverage for format and links modules (35 new tests)
- `<Plug>` mappings for all features (35+ mappings)
  - Full keymap customization support
  - Smart `hasmapto()` detection to avoid conflicts
  - Backward compatible with existing keymaps
- Comprehensive keymap customization documentation
- Complete `<Plug>` mapping reference in README

### Changed

- Default keymaps now check for existing mappings before setting
- Updated contribution guidelines to allow direct collaboration

### Fixed

- Critical keymap bug in visual mode mappings
- Visual mode `<Plug>` mappings now use Lua functions instead of string commands
- Added proper keymap descriptions for better discoverability

## [1.1.0] - 2025-01-19

### Added

- Links and References management module
  - Insert and edit markdown links
  - Convert text selection to links
  - Auto-convert bare URLs to markdown links
  - Convert between inline and reference-style links
  - Smart reference ID generation and reuse
- Support for multiple filetypes configuration
  - Plugin can now work with any filetype, not just markdown
  - Configurable via `filetypes` option in setup

### Changed

- Plugin now enables for configured filetypes instead of just markdown
- Updated documentation for multi-filetype support

### Fixed

- Corrected documentation keymaps to match implementation
- Fixed link detection edge cases
- Removed unimplemented features from config and docs

## [1.0.0] - 2025-01-19

### Added

#### Headers Module

- Header promotion/demotion with `<leader>h+` and `<leader>h-`
- Jump between headers with `]]` and `[[`
- Set specific header levels with `<leader>h1` through `<leader>h6`
- Generate Table of Contents with `<leader>ht`
- Update existing TOC with `<leader>hu`
- Follow TOC links with `gd`
- TOC duplicate prevention using HTML comment markers (`<!-- TOC -->` / `<!-- /TOC -->`)
- GitHub-style slug generation for anchors

#### List Module

- Auto-continuation of list items on `<CR>` in insert mode
- Context-aware `o` and `O` in normal mode for list items
- Intelligent list indentation with `<Tab>` and `<S-Tab>` (insert mode)
- Smart backspace with `<BS>` to remove empty list markers
- Automatic renumbering of ordered lists on text changes
- Manual renumbering with `<leader>mr`
- Debug command `<leader>md` for troubleshooting list detection
- Support for nested lists with proper indentation handling
- Empty list item removal (press `<CR>` twice to exit list)

#### Format Module

- Toggle bold formatting with `<leader>mb` (normal + visual mode)
- Toggle italic formatting with `<leader>mi` (normal + visual mode)
- Toggle strikethrough with `<leader>ms` (normal + visual mode)
- Toggle inline code with `<leader>mc` (normal + visual mode)
- Clear all formatting with `<leader>mC` (normal + visual mode)
- Smart word boundary detection for formatting operations

#### Documentation

- Comprehensive help file accessible via `:help markdown-plus`
- Complete API documentation for all modules
- Usage examples and troubleshooting guide
- Installation instructions for lazy.nvim

### Technical Details

- Context-aware keymaps that only activate when appropriate
- Proper fallback to default Vim behavior outside of lists
- No interference with normal mode operations
- Buffer-local keymaps for Markdown files only
- Automatic feature enablement via FileType autocmd

### Changed

- Initial stable release

### Fixed

- List operations now properly enter insert mode on non-list lines
- Fixed `<CR>` behavior to work correctly on regular text
- Removed global `<CR>` mapping that interfered with normal mode
- All keymaps now respect context (list vs non-list, insert vs normal)

---

## Historical Note

The improvements from Phase 1 and Phase 2 (testing infrastructure, type safety, code quality tools, CI/CD) were integrated into versions 1.1.0 and 1.2.0 as part of the overall development process. These foundational improvements support all current and future features.

[1.4.1]: https://github.com/YousefHadder/markdown-plus.nvim/compare/v1.4.0...v1.4.1
[1.4.0]: https://github.com/YousefHadder/markdown-plus.nvim/compare/v1.3.1...v1.4.0
[1.3.1]: https://github.com/YousefHadder/markdown-plus.nvim/compare/v1.3.0...v1.3.1
[1.3.0]: https://github.com/YousefHadder/markdown-plus.nvim/compare/v1.2.0...v1.3.0
[1.2.0]: https://github.com/YousefHadder/markdown-plus.nvim/releases/tag/v1.2.0
[1.1.0]: https://github.com/YousefHadder/markdown-plus.nvim/releases/tag/v1.1.0
[1.0.0]: https://github.com/YousefHadder/markdown-plus.nvim/releases/tag/v1.0.0
