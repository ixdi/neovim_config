# 0005: Shim deprecated APIs that plugins still call

Status: accepted, 2026-12-13.
Related: [SPEC-006](../specs/SPEC-006-checkhealth-warnings.md).

The `vim.F.if_nil`, `vim.treesitter.get_captures_at_pos` and `vim.uri_from_bufnr` warnings come from plugins whose latest upstream still calls them, so updating does not help and patching the plugin directories would be overwritten by `:packupdate`.
`lua/config/compat.lua` replaces each one with the implementation Neovim itself uses (`vim.nonnil`, `vim.treesitter.get_captures`, `vim.uri.from_buf`) minus the `vim.deprecate()` call.
This keeps the plugins working after Neovim 0.15 removes the old names, and each shim is installed only when its replacement exists.
The cost is that the config no longer surfaces these deprecations, so the improvements list tracks when to remove each shim.
