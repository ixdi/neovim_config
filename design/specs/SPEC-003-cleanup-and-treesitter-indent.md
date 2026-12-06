# SPEC-003: Cleanup and Treesitter indentation

Resolves the "Cleanup" items and the Treesitter indentation item in `design/improvements/IMPROVEMENTS.md`.
Every task is covered by an assertion in `tests/smoke.lua`.

## Tasks

- [x] **C1** Use Treesitter indentation only where it works.
  - [x] C1.1 Set the nvim-treesitter `indentexpr` only when the buffer's parser started and the language has an `indents` query.
  - [x] C1.2 Other filetypes keep their own indent script (for example Fortran) or the default indentation (for example CSV, which has a parser but no indent rules).
- [x] **C2** Remove plugins the config adds but never uses.
  - [x] C2.1 Remove noice.nvim (never set up) and its two lualine components, which could never show.
  - [x] C2.2 Remove fzf-lua and the second telescope add from `plugins/markdown.lua`; nothing uses them there.
- [x] **C3** Keep the lockfile in step with the config.
  - [x] C3.1 Drop lockfile entries for plugins the config does not add (Comment.nvim, fidget.nvim, lazydev.nvim, nui.nvim, nvim-notify, vim-snippets, and the plugins removed in C2).
  - [x] C3.2 Every committed lockfile entry is an active plugin after startup.
  - [x] C3.3 Add `:PackClean`, which asks before deleting installed plugins the config does not add; `vim.pack` keeps their lockfile entries until they leave the disk.
- [x] **C4** Set each option once.
  - [x] C4.1 Remove the `completeopt+=noselect` in `config/globals.lua`; `config/options.lua` overwrites it.
  - [x] C4.2 Remove the generic `guifont` from `config/options.lua`; the Neovide block in `config/gui.lua` is the only GUI setup.
