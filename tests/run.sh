#!/usr/bin/env bash
# Run the headless smoke test against the checkout this script lives in.
# Usage: tests/run.sh [script.lua]   (default: tests/smoke.lua)
#
# The run is hermetic: vim.pack writes its lockfile into stdpath("config") and
# installs missing plugins into stdpath("data"), so both point at throwaway
# copies. The data dir is cloned copy-on-write (APFS `cp -c`), which is cheap
# and lets the test reuse already installed plugins, parsers and Mason tools.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
script="$(cd "$(dirname "${1:-$root/tests/smoke.lua}")" && pwd)/$(basename "${1:-smoke.lua}")"
data_src="${XDG_DATA_HOME:-$HOME/.local/share}/nvim"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/config" "$tmp/data" "$tmp/state" "$tmp/cache"
rsync -a --exclude .git "$root/" "$tmp/config/nvim/"
if [[ -d "$data_src" ]]; then
	cp -cR "$data_src" "$tmp/data/nvim" 2>/dev/null || cp -R "$data_src" "$tmp/data/nvim"
fi

XDG_CONFIG_HOME="$tmp/config" \
	XDG_DATA_HOME="$tmp/data" \
	XDG_STATE_HOME="$tmp/state" \
	XDG_CACHE_HOME="$tmp/cache" \
	TEST_SCRIPT="$script" \
	TEST_REPO_ROOT="$root" \
	nvim --headless -c 'lua
		-- Fail instead of hanging on a script error or a stuck wait.
		vim.defer_fn(function() io.stdout:write("\ntimed out\n") vim.cmd("cq!") end, 600000)
		local ok, err = xpcall(dofile, debug.traceback, vim.env.TEST_SCRIPT)
		if not ok then io.stdout:write("\nerror: " .. err .. "\n") vim.cmd("cq!") end'
