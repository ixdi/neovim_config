# Features

## Native plugin builds with vim.pack

`config/pack.lua` adds `build` support that `vim.pack` lacks.
`require("config.pack").add(specs, builds)` registers a `PackChanged` hook before adding the plugins, then builds any plugin whose output file is missing.
It is used for telescope-fzf-native (`make`) and LuaSnip (`make install_jsregexp`).
A plugin built for the first time is usable after the next restart, because it was already loaded when the build started.
See [SPEC-001](../specs/SPEC-001-config-bug-fixes.md) T2 and T3.

## Headless smoke test

`tests/run.sh` loads the full configuration headless and runs `tests/smoke.lua`, which asserts the SPEC-001 fixes.
It runs against throwaway copies of the config, data, state and cache directories, so it never changes the real lockfile or plugins.
See [SPEC-001](../specs/SPEC-001-config-bug-fixes.md) T0.

## Open binary files externally

Opening a PDF or image hands it to the system default app with `vim.ui.open` and wipes the buffer.
See [SPEC-001](../specs/SPEC-001-config-bug-fixes.md) T11.

## Keymap hygiene checks

The smoke test fails if any `<leader>` or `<Space>` mapping is a prefix of another, or has no `desc`.
A prefix clash makes the shorter key wait `timeoutlen`, and a missing `desc` leaves a blank entry in mini.clue.
See [SPEC-002](../specs/SPEC-002-keymap-fixes.md) K3 and K5.

## `:PackClean`

Deletes installed plugins that the config no longer adds, after a confirmation that lists them.
`vim.pack` rewrites `nvim-pack-lock.json` at startup to match what is installed, so removing a plugin from the config is not enough to drop it from the lockfile.
See [SPEC-003](../specs/SPEC-003-cleanup-and-treesitter-indent.md) C3.

## Treesitter indentation where it works

The nvim-treesitter `indentexpr` is set only when a parser started and the language has an `indents` query.
Other filetypes keep their own indent script (for example Fortran) or the default indentation (for example CSV).
See [SPEC-003](../specs/SPEC-003-cleanup-and-treesitter-indent.md) C1.

## Quiet startup check

The smoke test fails if startup raises any WARN or ERROR notification, so warnings like a missing Obsidian vault are caught before they reach the editor.
See [SPEC-004](../specs/SPEC-004-remove-obsidian.md) O1.
