# Improvements

Found in the 2026-12-06 review and not yet done.
Related: [SPEC-001](../specs/SPEC-001-config-bug-fixes.md), [SPEC-003](../specs/SPEC-003-cleanup-and-treesitter-indent.md).

## Keymaps

- multicursor.nvim maps `<C-a>` to "add cursors at all matches", which replaces Vim's increment-number command.

## Fragile code

- `blink.cmp` runs `build():wait(60000)` on every startup; it can block startup for up to a minute after an update. Move it to `config.pack`.
- The blink keymap has no key to open the menu or jump through snippet placeholders, and `<Esc>` needs two presses to leave insert mode while the menu is open.
- Telescope `file_ignore_patterns` are Lua patterns, so `".git"` also hides `digit` and `.github`, and `"packages"` hides every packages folder.
- lazy.nvim keys (`event`, `cmd`, `main`, `build`, `cond`) are still present in several `vim.pack` specs, where they are ignored.

## Cleanup

- If the stashed `textwidth=120` comes back, limit it to code filetypes: with the default `formatoptions` it hard-wraps Markdown prose.
