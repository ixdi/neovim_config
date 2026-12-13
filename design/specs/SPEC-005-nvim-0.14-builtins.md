# SPEC-005: Adopt Neovim 0.12-0.14 built-ins and fix deprecations

Review of the config against Neovim v0.14.0-dev release notes (`news-0.12.txt`, `news-0.13.txt`, `news.txt`) and `:checkhealth`, 2026-12-13.
Every task is covered by an assertion in `tests/smoke.lua`.

## Tasks

- [x] **B1** Remove bufferline.nvim (no tabline).
  - [x] B1.1 bufferline calls `vim.F.if_nil`, deprecated and removed in Nvim 0.15; upstream has had no commits since 2025-01.
  - [x] B1.2 Drop its pin keymaps (`,bp`, `,bP`); keep the mini.bufremove keymaps (`,bd`, `,bD`, `,bo`) in `plugins/buffers.lua`.
  - [x] B1.3 `:checkhealth vim.deprecated` shows no deprecated call made from this config or bufferline. The remaining `vim.F.if_nil` calls are upstream in telescope, plenary, LuaSnip, nvim-web-devicons and telescope-fzf-native (still present in telescope's latest upstream as of 2026-12-13).
- [x] **B2** Use `buf` instead of the deprecated `buffer` key in `vim.keymap.set` opts.
- [x] **B3** Commit the lockfile at the installed plugin revisions.
  - [x] B3.1 Every lockfile entry's `rev` matches the installed plugin's HEAD, so `:checkhealth vim.pack` reports no "not at expected revision".
- [x] **B4** Keep mini.files as the directory explorer.
  - [x] B4.1 Disable the built-in directory browser with `vim.g.loaded_nvim_dir_plugin = 1`.
  - [x] B4.2 Keep `loaded_netrw` / `loaded_netrwPlugin`: despite the docs, `runtime/plugin/netrwPlugin.vim` still runs `packadd netrw` unless they are set.
- [x] **B5** Replace the custom package commands with `:packupdate` and `:packdel`.
  - [x] B5.1 Remove `:PackUpdate`, `:PackDelete` and `:PackClean`; `:packdel ++all` replaces `:PackClean`.
- [x] **B6** Replace mini.comment with built-in commenting (`gc`, `gcc`, `o_gc`).
- [x] **B7** Replace telescope-undo.nvim with the built-in `nvim.undotree` package on `,z`.
- [x] **B8** Replace multicursor.nvim with built-in multicursor (`Q`, `<C-LeftMouse>`, `zq`, `CTRL-L`, `gQ`).
- [x] **B9** Delete the LSP `gr*` defaults with one `vim.keymap.del` list, including `grx` and Visual-mode `gra`.
