# SPEC-001: Configuration bug fixes

Fixes eleven bugs found in a review of the configuration on 2026-12-06.
Each bug either produced wrong output, silently skipped work, or bound a key to a no-op.
Every task is covered by an assertion in `tests/smoke.lua`, run with `tests/run.sh`.

## Tasks

- [x] **T0** Test harness
  - [x] T0.1 Add `tests/smoke.lua` that loads the full config headless and asserts each fix.
  - [x] T0.2 Add `tests/run.sh` that runs the smoke test against the checkout it lives in.
  - [x] T0.3 Make the run hermetic (copied config, copy-on-write data dir, temp state and cache) so `vim.pack` cannot touch the real lockfile or plugins.
  - [x] T0.4 Exit non-zero on script errors and after a 10 minute watchdog instead of hanging.
- [x] **T1** Stop printing `default` at startup.
  - [x] T1.1 Remove `vim.cmd([[colorscheme "nordic"]])` from `plugins/themes.lua`; the `"` starts a Vimscript comment, so it ran a bare `:colorscheme`.
- [x] **T2** Build `telescope-fzf-native` under `vim.pack`.
  - [x] T2.1 Add `config/pack.lua` with `build(name, cmd, artifact)`: runs on `PackChanged` install/update and whenever the artifact is missing.
  - [x] T2.2 Replace the ignored lazy.nvim `build`/`cond` keys in `plugins/telescope.lua`.
- [x] **T3** Build LuaSnip's `jsregexp`.
  - [x] T3.1 Use `config/pack.lua` with the correct package name (`LuaSnip`) and argv (`{ "make", "install_jsregexp" }`), registered before `vim.pack.add`.
  - [x] T3.2 Make `plugins/lua-snippets.lua` the only place that adds LuaSnip and load it before `plugins/blink.lua`, so the hook exists before LuaSnip is added.
- [x] **T4** Make blink.cmp use LuaSnip.
  - [x] T4.1 Set `snippets = { preset = "luasnip" }` so the LuaSnip loaders are not dead code.
- [x] **T5** Fix the replace-in-files mapping.
  - [x] T5.1 `:GrupFar` becomes `:GrugFar`.
- [x] **T6** Set up todo-comments.
  - [x] T6.1 Call `require("todo-comments").setup()` so keywords are highlighted and searchable.
- [x] **T7** Fix `:PackUpdate` without arguments.
  - [x] T7.1 Pass `nil` (update everything) when no arguments are given, instead of an empty list.
- [x] **T8** Fix mason-lspconfig server names.
  - [x] T8.1 `tailwindcss-language-server` (Mason package name) becomes `tailwindcss` (server name).
  - [x] T8.2 Every `automatic_enable` entry must resolve to an LSP config.
- [x] **T9** Replace the non-existent lualine `spaces` component.
  - [x] T9.1 Show indentation style and width with a small function component.
- [x] **T10** Make `,na` do something visible.
  - [x] T10.1 Bind it to `MiniNotify.clear()` ("Clear notifications"); history stays on `,nh`.
- [x] **T11** Open PDFs and images with the macOS default app.
  - [x] T11.1 Replace the Linux-only `evince` / `loupe` calls with `vim.ui.open`.
