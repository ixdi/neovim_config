# Changelog

All notable changes to this configuration are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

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
