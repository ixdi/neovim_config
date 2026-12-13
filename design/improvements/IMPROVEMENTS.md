# Improvements

Found in the 2026-12-06 review and not yet done.
Related: [SPEC-001](../specs/SPEC-001-config-bug-fixes.md), [SPEC-003](../specs/SPEC-003-cleanup-and-treesitter-indent.md).

## Keymaps

- None open.

## Fragile code

- `blink.cmp` runs `build():wait(60000)` on every startup; it can block startup for up to a minute after an update. Move it to `config.pack`.
- The blink keymap has no key to open the menu or jump through snippet placeholders, and `<Esc>` needs two presses to leave insert mode while the menu is open.
- Telescope `file_ignore_patterns` are Lua patterns, so `".git"` also hides `digit` and `.github`, and `"packages"` hides every packages folder.
- lazy.nvim keys (`event`, `cmd`, `main`, `build`, `cond`) are still present in several `vim.pack` specs, where they are ignored.

## Before Neovim 0.15

- `lua/config/compat.lua` keeps plugins that call `vim.F.if_nil`, `vim.treesitter.get_captures_at_pos` and `vim.uri_from_bufnr` working ([SPEC-006](../specs/SPEC-006-checkhealth-warnings.md)). Remove each shim once its plugins stop calling it: `grep -r` the plugin directory after `:packupdate`.
- copilot.vim could move to the built-in `vim.lsp.inline_completion` with `copilot-language-server` (no built-in status for lualine).
- nvim-colorizer's Tailwind LSP mode may now duplicate the built-in `vim.lsp.document_color`, which is on by default.

## Cleanup

- If the stashed `textwidth=120` comes back, limit it to code filetypes: with the default `formatoptions` it hard-wraps Markdown prose.
