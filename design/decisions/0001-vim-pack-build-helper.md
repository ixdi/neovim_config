# 0001: Build native plugins with a PackChanged helper that also checks build output

Status: accepted, 2026-12-06.
Related: [SPEC-001](../specs/SPEC-001-config-bug-fixes.md) T2, T3.

`vim.pack` has no `build` key, so native code must be compiled from a `PackChanged` autocmd.
A hook alone is not enough: it must exist before `vim.pack.add`, and a plugin installed before the hook existed is never rebuilt.
That is how telescope-fzf-native and LuaSnip's jsregexp stayed unbuilt.

We chose one helper, `config/pack.lua`, that registers the hook before adding the plugins and also builds when a named output file is missing.
Checking the output file makes the build self-healing (after a manual `git clean` or a failed build) at the cost of one `stat` per plugin at startup.
Builds run asynchronously so startup is not blocked; the trade-off is that a freshly built library is picked up on the next restart.
