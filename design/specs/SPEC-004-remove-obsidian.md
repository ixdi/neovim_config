# SPEC-004: Remove obsidian.nvim

Startup showed `Skipping workspace 'coach': path does not exist` because the `coach` vault folder was deleted.
The user chose to remove obsidian.nvim entirely instead of keeping it for the remaining `personal` vault.
Every task is covered by an assertion in `tests/smoke.lua`.

## Tasks

- [x] **O1** Startup raises no warnings or errors.
  - [x] O1.1 No WARN or ERROR notification in mini.notify's history after startup.
- [x] **O2** Remove obsidian.nvim.
  - [x] O2.1 Delete `lua/plugins/obsidian.lua` and its `require` in `init.lua`.
  - [x] O2.2 Drop its lockfile entry (covered by the SPEC-003 lockfile check) and its README row.
