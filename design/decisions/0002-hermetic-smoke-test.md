# 0002: Run the smoke test against throwaway copies of every Neovim directory

Status: accepted, 2026-12-06.
Related: [SPEC-001](../specs/SPEC-001-config-bug-fixes.md) T0.

Loading the configuration is not read-only: `vim.pack` installs missing plugins into `stdpath("data")` and rewrites `nvim-pack-lock.json` in `stdpath("config")`.
A first, non-hermetic test run from a worktree reinstalled two plugins the user had removed and added them back to the real lockfile.

`tests/run.sh` therefore copies the config, clones the data directory copy-on-write (`cp -c` on APFS, about 10 seconds), and uses temporary state and cache directories.
The run reuses installed plugins, parsers and Mason tools without being able to change them.
