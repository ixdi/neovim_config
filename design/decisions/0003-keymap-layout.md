# 0003: Explorer on `-`, find files on `<Space>sf`, no leader prefix clashes

Status: accepted, 2026-12-06.
Related: [SPEC-002](../specs/SPEC-002-keymap-fixes.md).

`ee` and `f` shadowed built-in motions: `e` waited for a second key and `f{char}` was gone.
The user chose `-` for the explorer (the common oil/vinegar key, replacing a rarely used motion) and `<Space>sf` for find files, next to the other `<Space>s*` pickers.

For prefix clashes the longer mapping moved, so the frequent short key stays fast: grug-far to `<Space>sr`, yank history to `,yh` beside `,yc`, and "delete other buffers" to `,bo`.
mini.surround's `n`/`l` suffixes (`,sdn`, `,sdl`) are an intended clash and are exempt from the check.
