# SPEC-006: Clear `:checkhealth` warnings

`:checkhealth` reported three deprecations and 21 "Unknown filetype" warnings on Neovim v0.14.0-dev.
Every task is covered by an assertion in `tests/smoke.lua`.

## Tasks

- [x] **H1** Stop deprecation warnings from up-to-date plugins.
  - [x] H1.1 `vim.F.if_nil` (plenary, telescope, LuaSnip, nvim-web-devicons, telescope-fzf-native, telescope-ui-select), `vim.treesitter.get_captures_at_pos` (gitsigns, render-markdown, todo-comments) and `vim.uri_from_bufnr` (nvim-lspconfig) are still called by the latest upstream of every plugin (checked 2026-12-13).
  - [x] H1.2 `config/compat.lua`, loaded first, installs the same implementations Neovim uses (`vim.nonnil`, `vim.treesitter.get_captures`, `vim.uri.from_buf`) without the deprecation call, and only when those replacements exist.
  - [x] H1.3 This also keeps the plugins working once Neovim 0.15 removes the deprecated functions.
- [x] **H2** Drop LSP filetypes Neovim never detects.
  - [x] H2.1 Server configs list filetypes such as `mdx`, `ejs` or `superhtml` that Neovim's filetype detection never sets, so they can never match a buffer and only produce "Unknown filetype" warnings.
  - [x] H2.2 Filter each enabled server's `filetypes` to the ones Neovim knows, using the public `getcompletion('', 'filetype')` and `vim.filetype.inspect()`.
- [x] **H3** Disable the unused Node.js provider, like the Perl and Ruby providers.
