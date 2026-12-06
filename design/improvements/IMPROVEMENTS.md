# Improvements

Found in the 2026-12-06 review and not yet done.
Related: [SPEC-001](../specs/SPEC-001-config-bug-fixes.md).

## Keymaps

- `ee` in normal mode makes every `e` motion wait for `timeoutlen`; move the file explorer to `-` or `<leader>fe`.
- `f` is mapped to Telescope find_files, which removes the `f{char}` motion in normal mode.
- `<Space>f` / `<Space>fr`, `,p` / `,pu` and `,bd` / `,bda` are prefixes of each other, so the shorter key always waits.
- `<S-q>` uses `:bdelete`, which can close the window; `mini.bufremove` (already used by `,bd`) keeps the layout.
- gitsigns and header mappings have no `desc`, so mini.clue shows them blank.

## Fragile code

- `blink.cmp` runs `build():wait(60000)` on every startup; it can block startup for up to a minute after an update. Move it to `config.pack`.
- The blink keymap has no key to open the menu or jump through snippet placeholders, and `<Esc>` needs two presses to leave insert mode while the menu is open.
- Treesitter sets `indentexpr` for every filetype, even those without a parser, which overrides their own indent scripts.
- gitsigns uses deprecated `next_hunk`, `prev_hunk`, `undo_stage_hunk` and `toggle_deleted`, and its `map` helper sets each keymap twice.
- Telescope `file_ignore_patterns` are Lua patterns, so `".git"` also hides `digit` and `.github`, and `"packages"` hides every packages folder.
- lazy.nvim keys (`event`, `cmd`, `main`, `build`, `cond`) are still present in several `vim.pack` specs, where they are ignored.

## Cleanup

- `completeopt`, `guifont` and the colorscheme are set in two places each.
- Unused plugins remain on disk (Comment.nvim, fidget.nvim, lazydev.nvim, nui.nvim, nvim-notify, vim-snippets, noice.nvim, fzf-lua); remove them with `:PackDelete`.
- `textwidth=120` with the default `formatoptions` hard-wraps Markdown prose; consider limiting it to code filetypes.
