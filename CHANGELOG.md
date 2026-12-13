# Changelog

All notable changes to this configuration are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Removed

- bufferline.nvim and its pin keymaps (`,bp`, `,bP`): it calls `vim.F.if_nil`, removed in Neovim 0.15, and is unmaintained; there is no tabline now ([SPEC-005](design/specs/SPEC-005-nvim-0.14-builtins.md)).
- mini.comment, telescope-undo.nvim and multicursor.nvim, replaced by built-in commenting, `nvim.undotree` and multicursor.
- The custom `:PackUpdate`, `:PackDelete` and `:PackClean` commands, replaced by the built-in `:packupdate` and `:packdel` (`:packdel ++all` removes unused plugins).
- obsidian.nvim: its `coach` vault was deleted and startup warned about it on every launch ([SPEC-004](design/specs/SPEC-004-remove-obsidian.md)).
- noice.nvim (never set up) and its lualine components, and fzf-lua (unused) ([SPEC-003](design/specs/SPEC-003-cleanup-and-treesitter-indent.md)).
- Lockfile entries for plugins the config does not add: Comment.nvim, fidget.nvim, lazydev.nvim, nui.nvim, nvim-notify and vim-snippets.
- The generic `guifont` and the dead `completeopt+=noselect`; each option is now set once.

### Changed

- The file explorer opens with `-` instead of `ee`, at the current file or the cwd ([SPEC-002](design/specs/SPEC-002-keymap-fixes.md)).
- Telescope find_files moves from `f` to `<Space>sf`; `f{char}` is the built-in motion again.
- grug-far moves to `<Space>sr`, yank history to `,yh` and "delete other buffers" to `,bo`, so no leader key waits for a longer one.
- gitsigns: `,gtd` previews deleted lines inline; `,ghu` is removed because `,ghs` on a staged hunk unstages it.

### Fixed

- `:checkhealth` no longer reports `vim.F.if_nil`, `vim.treesitter.get_captures_at_pos` and `vim.uri_from_bufnr` deprecations: `config/compat.lua` replaces them with Neovim's own implementations, since the plugins' latest upstream still calls them ([SPEC-006](design/specs/SPEC-006-checkhealth-warnings.md)).
- `:checkhealth vim.lsp` no longer warns about 21 unknown filetypes: LSP configs keep only filetypes Neovim detects.
- The unused Node.js provider is disabled.
- Keymaps use the `buf` option instead of the deprecated `buffer`.
- The new LSP default `grx` and the Visual-mode `gra` are deleted along with the other `gr*` defaults.
- The built-in directory browser (Neovim 0.13) is disabled so directories always open in mini.files.
- The committed lockfile matches the installed plugin revisions.
- Treesitter indentation is only used for languages with indent rules; other filetypes keep their own indent script or the default.
- Every `e` motion no longer waits 400 ms for a possible `ee`.
- `<Space>f`, `,p` and `,bd` run immediately instead of waiting for `<Space>fr`, `,pu` and `,bda`.
- gitsigns mappings are set once each, use `nav_hunk` and `preview_hunk_inline` instead of deprecated functions, and have descriptions.
- Every `<leader>` and `<Space>` mapping has a description, so mini.clue labels them.

### Added

- `:PackClean` deletes installed plugins the config no longer adds, after asking.
- `config/pack.lua`: build steps for `vim.pack` plugins, run on install/update and whenever the build output is missing ([SPEC-001](design/specs/SPEC-001-config-bug-fixes.md)).
- `tests/run.sh` and `tests/smoke.lua`: a hermetic headless smoke test for the configuration.

### Changed

- blink.cmp expands snippets with LuaSnip, so the vscode and snipmate snippet loaders are used.
- `,na` now clears active notifications; history stays on `,nh`.
- PDFs and images open in the system default app through `vim.ui.open`.
- The lualine indentation component shows the style and width, for example `spaces:2`.

### Fixed

- Startup no longer prints `default` (a quoted `colorscheme "nordic"` ran a bare `:colorscheme`).
- telescope-fzf-native is now compiled; the lazy.nvim `build` key was ignored by `vim.pack`.
- LuaSnip's jsregexp module is now compiled; the hook used the wrong package name and argv, and was registered too late.
- `<Space>fr` opens grug-far (`:GrupFar` was a typo).
- todo-comments is set up, so keywords are highlighted and `:TodoTelescope` finds them.
- `:PackUpdate` without arguments updates every plugin instead of none.
- The Tailwind CSS language server is enabled under its LSP name `tailwindcss`.
- lualine no longer references the non-existent `spaces` component.
