# SPEC-005: Adopt Neovim 0.12-0.14 built-ins and fix deprecations

Review of the config against Neovim v0.14.0-dev release notes (`news-0.12.txt`, `news-0.13.txt`, `news.txt`) and `:checkhealth`, 2026-12-13.
Every task is covered by an assertion in `tests/smoke.lua`.

## Tasks

- [ ] **B1** Remove bufferline.nvim (no tabline).
  - [ ] B1.1 bufferline calls `vim.F.if_nil`, deprecated and removed in Nvim 0.15; upstream has had no commits since 2025-01.
  - [ ] B1.2 Drop its pin keymaps (`,bp`, `,bP`); keep the mini.bufremove keymaps (`,bd`, `,bD`, `,bo`) in `plugins/buffers.lua`.
  - [ ] B1.3 `:checkhealth vim.deprecated` reports nothing.
- [ ] **B2** Use `buf` instead of the deprecated `buffer` key in `vim.keymap.set` opts.
- [ ] **B3** Commit the lockfile at the installed plugin revisions.
  - [ ] B3.1 Every lockfile entry's `rev` matches the installed plugin's HEAD, so `:checkhealth vim.pack` reports no "not at expected revision".
- [ ] **B4** Keep mini.files as the directory explorer.
  - [ ] B4.1 Disable the built-in directory browser with `vim.g.loaded_nvim_dir_plugin = 1`.
  - [ ] B4.2 Drop `loaded_netrw` / `loaded_netrwPlugin`; netrw is opt-in (`:packadd netrw`).
- [ ] **B5** Replace the custom package commands with `:packupdate` and `:packdel`.
  - [ ] B5.1 Remove `:PackUpdate`, `:PackDelete` and `:PackClean`; `:packdel ++all` replaces `:PackClean`.
- [ ] **B6** Replace mini.comment with built-in commenting (`gc`, `gcc`, `o_gc`).
- [ ] **B7** Replace telescope-undo.nvim with the built-in `nvim.undotree` package on `,z`.
- [ ] **B8** Replace multicursor.nvim with built-in multicursor (`Q`, `<C-LeftMouse>`, `zq`, `CTRL-L`, `gQ`).
- [ ] **B9** Delete the LSP `gr*` defaults with one `vim.keymap.del` list, including `grx` and Visual-mode `gra`.
