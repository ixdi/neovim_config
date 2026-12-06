# SPEC-002: Keymap fixes

Fixes the keymap conflicts found in the 2026-12-06 review and listed in `design/improvements/IMPROVEMENTS.md`.
A mapping whose lhs is a prefix of another makes the shorter key wait `timeoutlen` (400 ms) before it runs.
Every task is covered by an assertion in `tests/smoke.lua`.

## Tasks

- [x] **K1** Open the file explorer with `-` instead of `ee`.
  - [x] K1.1 `ee` made every `e` motion wait for a second key; remove it.
  - [x] K1.2 `-` opens mini.files at the current file, its folder for a new unsaved file, or the cwd for terminal and scratch buffers.
- [x] **K2** Give `f` back to Vim.
  - [x] K2.1 Unmap `f` in normal mode so `f{char}` works again.
  - [x] K2.2 Open Telescope find_files with `<Space>sf`, next to the other `<Space>s*` pickers.
- [x] **K3** Remove leader prefix clashes.
  - [x] K3.1 grug-far moves from `<Space>fr` to `<Space>sr`, so live grep on `<Space>f` runs immediately.
  - [x] K3.2 Yank history moves from `,p` to `,yh` (next to `,yc`), so `,pu` no longer shadows it.
  - [x] K3.3 "Delete other buffers" moves from `,bda` to `,bo`, so `,bd` runs immediately.
  - [x] K3.4 No `<leader>` or `<Space>` mapping is a prefix of another one.
- [x] **K4** Clean up gitsigns mappings.
  - [x] K4.1 Set each buffer mapping once (the helper set it twice).
  - [x] K4.2 Replace deprecated `next_hunk` / `prev_hunk` with `nav_hunk`, and `toggle_deleted` with `preview_hunk_inline`.
  - [x] K4.3 Drop `,ghu` (`undo_stage_hunk` is deprecated; `,ghs` on a staged hunk now unstages it).
  - [x] K4.4 Give every mapping a `desc`.
- [x] **K5** Every `<leader>` and `<Space>` mapping has a `desc`, so mini.clue can label it.
