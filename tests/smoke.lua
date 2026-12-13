-- Headless smoke test for the configuration (SPEC-001).
-- Run through tests/run.sh, which loads this checkout's init.lua first.

local failures = {}
local passed = 0

local function check(id, desc, fn)
	local ok, err = pcall(fn)
	if ok then
		passed = passed + 1
		io.stdout:write(("ok   %s %s\n"):format(id, desc))
	else
		table.insert(failures, id)
		io.stdout:write(("FAIL %s %s\n     %s\n"):format(id, desc, tostring(err)))
	end
end

-- Temporarily replace `tbl[key]` while `fn` runs.
local function with_stub(tbl, key, stub, fn)
	local orig = tbl[key]
	tbl[key] = stub
	local ok, err = pcall(fn)
	tbl[key] = orig
	if not ok then
		error(err, 0)
	end
end

-- Wait for a build started at startup by config.pack, then check its output.
local function wait_for_build(name, artifact)
	local pack = require("config.pack")
	local done = vim.wait(180000, function()
		return not pack.is_running(name)
	end, 200)
	assert(done, name .. " build did not finish in 3 minutes")
	local path = vim.fs.joinpath(vim.pack.get({ name })[1].path, artifact)
	assert(vim.uv.fs_stat(path), "missing build output " .. path)
end

local function keymap(mode, lhs)
	local map = vim.fn.maparg(lhs, mode, false, true)
	assert(map.lhs, ("no %s-mode mapping for %s"):format(mode, lhs))
	return map
end

check("T1", "startup does not print the colorscheme name", function()
	local messages = vim.fn.execute("messages")
	assert(not messages:find("default"), "startup messages contain 'default': " .. messages)
	assert(vim.g.colors_name == "nordic", "colorscheme is " .. tostring(vim.g.colors_name))
end)

check("T2", "config.pack builds a plugin whose artifact is missing", function()
	local calls = {}
	local system = vim.system
	with_stub(vim, "system", function(cmd, opts, ...)
		-- vim.pack.get() itself shells out to git; only record the build.
		if cmd[1] == "git" then
			return system(cmd, opts, ...)
		end
		table.insert(calls, { cmd = cmd, cwd = opts.cwd })
		return {}
	end, function()
		require("config.pack").ensure_built("plenary.nvim", { "true" }, "does/not/exist")
	end)
	assert(#calls == 1, "expected one build, got " .. #calls)
	assert(vim.deep_equal(calls[1].cmd, { "true" }), vim.inspect(calls[1].cmd))
	assert(calls[1].cwd:match("plenary%.nvim$"), calls[1].cwd)
end)

check("T2", "telescope registers an fzf-native build hook", function()
	local hooks = vim.api.nvim_get_autocmds({ event = "PackChanged" })
	local found = vim.iter(hooks):any(function(h)
		return h.desc == "Build telescope-fzf-native.nvim"
	end)
	assert(found, "no PackChanged hook for telescope-fzf-native.nvim")
end)

check("T2", "fzf-native gets built (end to end)", function()
	wait_for_build("telescope-fzf-native.nvim", "build/libfzf.so")
end)

check("T3", "LuaSnip jsregexp gets built (end to end)", function()
	wait_for_build("LuaSnip", "deps/luasnip-jsregexp.so")
end)

check("T3", "LuaSnip update runs `make install_jsregexp`", function()
	local calls = {}
	local path = vim.pack.get({ "LuaSnip" })[1].path
	with_stub(vim, "system", function(cmd, opts)
		table.insert(calls, { cmd = cmd, cwd = opts.cwd })
		return {}
	end, function()
		vim.api.nvim_exec_autocmds("PackChanged", {
			data = { kind = "update", spec = { name = "LuaSnip" }, path = path, active = true },
		})
	end)
	assert(#calls == 1, "expected one build, got " .. #calls)
	assert(vim.deep_equal(calls[1].cmd, { "make", "install_jsregexp" }), vim.inspect(calls[1].cmd))
	assert(calls[1].cwd == path, calls[1].cwd)
end)

check("T4", "blink.cmp uses the LuaSnip snippet engine", function()
	local preset = require("blink.cmp.config").snippets.preset
	assert(preset == "luasnip", "snippets.preset is " .. tostring(preset))
end)

check("T5", "<Space>sr opens grug-far (moved from <Space>fr by SPEC-002 K3)", function()
	local rhs = keymap("n", "<Space>sr").rhs or ""
	local cmd = rhs:match("^<[Cc][Mm][Dd]>(%w+)") or rhs:match("^:(%w+)")
	assert(cmd and vim.fn.exists(":" .. cmd) == 2, ("mapping runs unknown command %q"):format(rhs))
end)

check("T6", "todo-comments is set up", function()
	assert(require("todo-comments.config").loaded, "todo-comments setup() was never called")
end)

check("T8", "every mason-lspconfig automatic_enable entry is an LSP config", function()
	local names = require("mason-lspconfig.settings").current.automatic_enable
	assert(type(names) == "table", "automatic_enable is not a list")
	local bad = vim.tbl_filter(function(name)
		return vim.lsp.config[name] == nil
	end, names)
	assert(#bad == 0, "not LSP configs: " .. table.concat(bad, ", "))
end)

check("T9", "lualine only uses components that exist", function()
	local bad = {}
	for _, section in pairs(require("lualine").get_config().sections) do
		for _, comp in ipairs(section) do
			local name = type(comp) == "table" and comp[1] or comp
			if type(name) == "string" then
				local found = pcall(require, "lualine.components." .. name)
					or vim.api.nvim_get_runtime_file("lua/lualine/components/" .. name .. "*", false)[1]
				if not found then
					table.insert(bad, name)
				end
			end
		end
	end
	assert(#bad == 0, "unknown components: " .. table.concat(bad, ", "))
end)

check("T10", ",na clears notifications", function()
	local cleared = false
	with_stub(require("mini.notify"), "clear", function()
		cleared = true
	end, function()
		keymap("n", ",na").callback()
	end)
	assert(cleared, ",na did not call MiniNotify.clear()")
end)

check("T11", "images and PDFs open in the system default app", function()
	for _, ext in ipairs({ "pdf", "png" }) do
		local opened
		local file = vim.fn.tempname() .. "." .. ext
		with_stub(vim.ui, "open", function(path)
			opened = path
			return {}, nil
		end, function()
			vim.cmd.edit(vim.fn.fnameescape(file))
		end)
		-- Compare resolved paths: on macOS /var is a symlink to /private/var.
		local function real(path)
			return vim.uv.fs_realpath(vim.fs.dirname(path)) .. "/" .. vim.fs.basename(path)
		end
		assert(opened and real(opened) == real(file), ("%s: vim.ui.open got %s"):format(ext, tostring(opened)))
		-- The buffer is wiped on the next tick (it cannot be deleted inside its own BufReadCmd).
		local wiped = vim.wait(1000, function()
			return vim.fn.bufexists(file) == 0
		end)
		assert(wiped, ext .. ": buffer was not wiped")
	end
end)

-- SPEC-002: keymaps --------------------------------------------------------

local function no_keymap(mode, lhs)
	local map = vim.fn.maparg(lhs, mode, false, true)
	assert(not map.lhs, ("%s-mode %s is still mapped"):format(mode, lhs))
end

-- Global mappings under <leader> (",") or <Space>, the keys this config owns.
local function leader_maps()
	local maps = {}
	for _, mode in ipairs({ "n", "x" }) do
		for _, map in ipairs(vim.api.nvim_get_keymap(mode)) do
			local lhs = map.lhs:gsub("^<Space>", " ")
			if lhs:match("^[, ]") and not map.lhs:find("<Plug>", 1, true) then
				table.insert(maps, { mode = mode, lhs = lhs, desc = map.desc })
			end
		end
	end
	return maps
end

check("K1", "ee no longer shadows the e motion", function()
	no_keymap("n", "ee")
end)

check("K1", "- opens mini.files at the current file, or the cwd without one", function()
	local opened = {}
	with_stub(MiniFiles, "open", function(path)
		table.insert(opened, path or "<nil>")
	end, function()
		local file = vim.fn.tempname() .. ".txt"
		vim.fn.writefile({ "x" }, file)
		vim.cmd.edit(vim.fn.fnameescape(file))
		keymap("n", "-").callback()
		vim.cmd.enew()
		keymap("n", "-").callback()
		-- On macOS /var is a symlink to /private/var.
		assert(vim.uv.fs_realpath(opened[1]) == vim.uv.fs_realpath(file), "named buffer opened " .. tostring(opened[1]))
		assert(opened[2] == vim.fn.getcwd(), "unnamed buffer opened " .. tostring(opened[2]))
	end)
end)

check("K2", "f is the built-in motion again", function()
	no_keymap("n", "f")
end)

check("K2", "<Space>sf opens find_files", function()
	local map = keymap("n", "<Space>sf")
	assert(map.callback == require("telescope.builtin").find_files, "<Space>sf is not find_files")
end)

check("K3", "grug-far, yank history and delete-others moved off clashing keys", function()
	no_keymap("n", "<Space>fr")
	no_keymap("n", ",p")
	no_keymap("n", ",bda")
	local rhs = keymap("n", "<Space>sr").rhs or ""
	assert(rhs:find("GrugFar", 1, true), "<Space>sr runs " .. rhs)
	keymap("n", ",yh")
	keymap("n", ",bo")
end)

check("K3", "no <leader>/<Space> mapping is a prefix of another", function()
	local maps = leader_maps()
	local clashes = {}
	for _, a in ipairs(maps) do
		for _, b in ipairs(maps) do
			local suffix = b.lhs:sub(#a.lhs + 1)
			-- mini.surround's next/last suffixes (,sdn / ,sdl) are by design.
			local surround = (a.desc or ""):lower():find("surround") and (suffix == "n" or suffix == "l")
			if a.mode == b.mode and #suffix > 0 and b.lhs:sub(1, #a.lhs) == a.lhs and not surround then
				table.insert(clashes, ("%s: %q < %q"):format(a.mode, a.lhs, b.lhs))
			end
		end
	end
	assert(#clashes == 0, "prefix clashes: " .. table.concat(clashes, ", "))
end)

check("K4", "gitsigns maps use nav_hunk / preview_hunk_inline and all have a desc", function()
	local gs = package.loaded.gitsigns
	local calls = {}
	local buf = vim.api.nvim_create_buf(true, false)
	vim.api.nvim_set_current_buf(buf)
	local function spy(name)
		return function(...)
			table.insert(calls, { name, ... })
		end
	end
	with_stub(gs, "nav_hunk", spy("nav_hunk"), function()
		with_stub(gs, "preview_hunk_inline", spy("preview_hunk_inline"), function()
			require("gitsigns.config").config.on_attach(buf)
			vim.fn.maparg("]c", "n", false, true).callback()
			vim.fn.maparg(",gtd", "n", false, true).callback()
			vim.wait(500, function()
				return #calls >= 2
			end)
		end)
	end)
	-- ]c schedules nav_hunk, so it is recorded after the synchronous ,gtd call.
	local by_name = {}
	for _, call in ipairs(calls) do
		by_name[call[1]] = call
	end
	assert(
		by_name.nav_hunk and by_name.nav_hunk[2] == "next",
		"]c did not call nav_hunk('next'): " .. vim.inspect(calls)
	)
	assert(by_name.preview_hunk_inline, ",gtd did not call preview_hunk_inline: " .. vim.inspect(calls))
	assert(vim.fn.maparg(",ghu", "n") == "", ",ghu (undo_stage_hunk) is still mapped")
	local missing = {}
	for _, mode in ipairs({ "n", "x", "o" }) do
		for _, map in ipairs(vim.api.nvim_buf_get_keymap(buf, mode)) do
			if not map.desc then
				table.insert(missing, mode .. " " .. map.lhs)
			end
		end
	end
	assert(#missing == 0, "gitsigns maps without desc: " .. table.concat(missing, ", "))
end)

check("K5", "every <leader>/<Space> mapping has a desc", function()
	local missing = {}
	for _, map in ipairs(leader_maps()) do
		if not map.desc or map.desc == "" then
			table.insert(missing, ("%s %q"):format(map.mode, map.lhs))
		end
	end
	assert(#missing == 0, "no desc: " .. table.concat(missing, ", "))
end)

-- SPEC-003: cleanup and Treesitter indentation ----------------------------

local TS_INDENT = "v:lua.require'nvim-treesitter'.indentexpr()"

local function indentexpr_for(filetype)
	local buf = vim.api.nvim_create_buf(true, false)
	vim.api.nvim_set_current_buf(buf)
	vim.bo[buf].filetype = filetype
	return vim.bo[buf].indentexpr
end

check("C1", "Treesitter indentation is used where the language has indent rules", function()
	assert(indentexpr_for("lua") == TS_INDENT, "lua indentexpr: " .. indentexpr_for("lua"))
end)

check("C1", "filetypes without a parser keep their own indent script", function()
	local expr = indentexpr_for("fortran")
	assert(expr ~= TS_INDENT and expr ~= "", "fortran indentexpr: " .. expr)
end)

check("C1", "parsers without indent rules keep the default indentation", function()
	assert(indentexpr_for("csv") ~= TS_INDENT, "csv uses the Treesitter indentexpr without an indents query")
end)

check("C2", "noice.nvim and fzf-lua are not loaded", function()
	local active = {}
	for _, plugin in ipairs(vim.pack.get()) do
		active[plugin.spec.name] = plugin.active
	end
	assert(not active["noice.nvim"], "noice.nvim is active")
	assert(not active["fzf-lua"], "fzf-lua is active")
end)

check("C3", "every committed lockfile entry is a plugin the config adds", function()
	-- Read the checkout's lockfile: vim.pack rewrites the copy at startup to
	-- match the plugins on disk, which includes ones the config no longer adds.
	local path = vim.env.TEST_REPO_ROOT .. "/nvim-pack-lock.json"
	local lock = vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
	local active = {}
	for _, plugin in ipairs(vim.pack.get()) do
		active[plugin.spec.name] = plugin.active
	end
	local stale = vim.tbl_filter(function(name)
		return not active[name]
	end, vim.tbl_keys(lock.plugins))
	table.sort(stale)
	assert(#stale == 0, "stale lockfile entries: " .. table.concat(stale, ", "))
end)

check("C4", "completeopt and guifont are each set in one place", function()
	local counts = { completeopt = 0, guifont = 0 }
	for _, file in
		ipairs(vim.fs.find(function(name)
			return name:match("%.lua$")
		end, { path = vim.fn.stdpath("config") .. "/lua", type = "file", limit = math.huge }))
	do
		for _, line in ipairs(vim.fn.readfile(file)) do
			if not line:match("^%s*%-%-") then
				for option in pairs(counts) do
					if line:find(option, 1, true) then
						counts[option] = counts[option] + 1
					end
				end
			end
		end
	end
	assert(counts.completeopt == 1 and counts.guifont == 1, vim.inspect(counts))
end)

-- SPEC-004: clean startup -------------------------------------------------

check("O1", "startup raises no warnings or errors", function()
	local levels = { [vim.log.levels.WARN] = "WARN", [vim.log.levels.ERROR] = "ERROR" }
	local bad = {}
	for _, notif in ipairs(require("mini.notify").get_all()) do
		local level = levels[vim.log.levels[notif.level] or notif.level]
		if level then
			table.insert(bad, level .. ": " .. notif.msg)
		end
	end
	assert(#bad == 0, table.concat(bad, "\n     "))
end)

-- SPEC-005: Neovim 0.12-0.14 built-ins ------------------------------------

local function active_plugins()
	local active = {}
	for _, plugin in ipairs(vim.pack.get()) do
		active[plugin.spec.name] = plugin.active
	end
	return active
end

local function config_lua_lines()
	local out = {}
	local files = vim.fs.find(function(name)
		return name:match("%.lua$")
	end, { path = vim.env.TEST_REPO_ROOT .. "/lua", type = "file", limit = math.huge })
	for _, file in ipairs(files) do
		for lnum, line in ipairs(vim.fn.readfile(file)) do
			if not line:match("^%s*%-%-") then
				table.insert(out, { file = vim.fs.basename(file), lnum = lnum, text = line })
			end
		end
	end
	return out
end

check("B1", "bufferline is gone, no tabline, buffer keys kept", function()
	assert(not active_plugins()["bufferline.nvim"], "bufferline.nvim is active")
	assert(vim.o.showtabline == 0, "showtabline is " .. vim.o.showtabline)
	no_keymap("n", ",bp")
	no_keymap("n", ",bP")
	for _, lhs in ipairs({ ",bd", ",bD", ",bo" }) do
		keymap("n", lhs)
	end
end)

check("B1", "no deprecated API is called from the config or bufferline", function()
	vim.cmd("checkhealth vim.deprecated")
	-- :checkhealth fills its buffer asynchronously.
	local lines = {}
	local done = vim.wait(10000, function()
		lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
		local report = table.concat(lines, "\n")
		return report:find("vim.deprecated:", 1, true) ~= nil and not report:find("Running", 1, true)
	end, 100)
	vim.cmd("bwipeout!")
	assert(done, "checkhealth did not finish")
	-- The first frame after "stack traceback:" is the code that made the call.
	-- Upstream plugins (telescope, plenary, ...) still call vim.F.if_nil.
	local offenders = {}
	for i, line in ipairs(lines) do
		if line:find("stack traceback:", 1, true) and lines[i + 1] then
			local caller = vim.trim(lines[i + 1])
			if caller:find("/config/nvim/", 1, true) or caller:find("bufferline", 1, true) then
				table.insert(offenders, caller)
			end
		end
	end
	assert(#offenders == 0, "deprecated calls from: " .. table.concat(offenders, ", "))
end)

check("B2", "no keymap uses the deprecated `buffer` option", function()
	local bad = {}
	for _, line in ipairs(config_lua_lines()) do
		if line.text:match("[{,]%s*buffer%s*=") then
			table.insert(bad, line.file .. ":" .. line.lnum)
		end
	end
	assert(#bad == 0, "buffer = used at " .. table.concat(bad, ", "))
end)

check("B3", "every lockfile rev matches the installed plugin", function()
	local lock = vim.json.decode(table.concat(vim.fn.readfile(vim.env.TEST_REPO_ROOT .. "/nvim-pack-lock.json"), "\n"))
	local stale = {}
	for _, plugin in ipairs(vim.pack.get()) do
		local entry = lock.plugins[plugin.spec.name]
		if entry and plugin.active then
			local head =
				vim.trim(vim.system({ "git", "-C", plugin.path, "rev-parse", "HEAD" }, { text = true }):wait().stdout)
			if head ~= entry.rev then
				table.insert(stale, plugin.spec.name)
			end
		end
	end
	table.sort(stale)
	assert(#stale == 0, "lockfile behind installed plugins: " .. table.concat(stale, ", "))
end)

check("B4", "directories open in mini.files, not the built-in browser or netrw", function()
	assert(vim.g.loaded_nvim_dir_plugin == 1, "built-in directory browser is enabled")
	assert(vim.fn.exists(":Explore") == 0, "netrw is loaded")
	assert(vim.fn.maparg("<Plug>(nvim-dir-open)", "n") == "", "built-in directory browser is loaded")
	-- 'filetype' is "directory" for any directory buffer, so check who opened it.
	vim.cmd("tabnew")
	vim.cmd.edit(vim.fn.fnameescape(vim.fn.stdpath("config")))
	local by_builtin = vim.b.nvim_dir ~= nil
	-- mini.files opens the explorer on the next tick.
	local by_minifiles = vim.wait(1000, function()
		return MiniFiles.get_explorer_state() ~= nil
	end)
	pcall(MiniFiles.close)
	vim.cmd("silent! tabclose!")
	assert(not by_builtin, "directory opened in the built-in browser")
	assert(by_minifiles, "mini.files did not open the directory")
end)

check("B5", "built-in :packupdate / :packdel replace the custom commands", function()
	for _, cmd in ipairs({ "PackUpdate", "PackDelete", "PackClean" }) do
		assert(vim.fn.exists(":" .. cmd) == 0, ":" .. cmd .. " still exists")
	end
	for _, cmd in ipairs({ "packupdate", "packdel" }) do
		assert(vim.fn.exists(":" .. cmd) == 2, ":" .. cmd .. " is missing")
	end
end)

check("B6", "built-in gcc comments a line without mini.comment", function()
	assert(not active_plugins()["mini.comment"], "mini.comment is active")
	vim.cmd("tabnew")
	local buf = vim.api.nvim_get_current_buf()
	vim.bo[buf].filetype = "lua"
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "local x = 1" })
	vim.cmd.normal("gcc")
	local line = vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1]
	assert(line == "-- local x = 1", "gcc produced " .. line)
end)

check("B7", ",z opens the built-in undotree", function()
	assert(not active_plugins()["telescope-undo.nvim"], "telescope-undo.nvim is active")
	local rhs = keymap("n", ",z").rhs or ""
	assert(rhs:find("Undotree", 1, true), ",z runs " .. rhs)
	assert(vim.fn.exists(":Undotree") == 2, ":Undotree is not available")
end)

check("B8", "built-in multicursor keys are not overridden", function()
	assert(not active_plugins()["multicursor.nvim"], "multicursor.nvim is active")
	for _, lhs in ipairs({ "Q", "<C-n>", "<C-a>", "<C-k>", "<C-q>" }) do
		no_keymap("n", lhs)
	end
end)

check("B9", "all LSP gr* defaults are deleted", function()
	for _, lhs in ipairs({ "gra", "gri", "grn", "grr", "grt", "grx" }) do
		no_keymap("n", lhs)
	end
	no_keymap("x", "gra")
end)

-- SPEC-006: :checkhealth warnings -----------------------------------------

-- Run one healthcheck and return its report lines.
local function health_report(name)
	vim.cmd("checkhealth " .. name)
	local lines = {}
	local done = vim.wait(20000, function()
		lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
		local report = table.concat(lines, "\n")
		return report:find(name .. ":", 1, true) ~= nil and not report:find("Running", 1, true)
	end, 100)
	vim.cmd("bwipeout!")
	assert(done, ":checkhealth " .. name .. " did not finish")
	return lines
end

local function warnings(lines, pattern)
	return vim.tbl_filter(function(line)
		return line:find("WARNING", 1, true) ~= nil and (not pattern or line:find(pattern) ~= nil)
	end, lines)
end

check("H1", "deprecated functions still called by plugins work without warnings", function()
	assert(vim.F.if_nil(nil, false, 3) == false, "vim.F.if_nil changed behaviour")
	vim.cmd("tabnew")
	vim.cmd.edit(vim.fn.fnameescape(vim.fn.stdpath("config") .. "/init.lua"))
	local buf = vim.api.nvim_get_current_buf()
	assert(vim.uri_from_bufnr(buf) == vim.uri.from_buf(buf), "vim.uri_from_bufnr changed behaviour")
	local old = vim.treesitter.get_captures_at_pos(buf, 0, 0)
	assert(#old > 0, "get_captures_at_pos found no captures in init.lua")
	assert(vim.deep_equal(old, vim.treesitter.get_captures(buf, { 0, 0 })), "get_captures_at_pos changed behaviour")
	vim.cmd("silent! tabclose!")
	local bad = warnings(health_report("vim.deprecated"))
	assert(#bad == 0, table.concat(bad, "\n     "))
end)

check("H2", "LSP configs only list filetypes Neovim detects", function()
	local bad = warnings(health_report("vim.lsp"), "Unknown filetype")
	assert(#bad == 0, #bad .. " unknown filetypes, e.g. " .. tostring(bad[1]))
	local tailwind = vim.lsp.config.tailwindcss.filetypes
	for _, ft in ipairs({ "html", "css", "typescriptreact", "vue" }) do
		assert(vim.list_contains(tailwind, ft), "tailwindcss lost filetype " .. ft)
	end
end)

check("H3", "the unused Node.js provider is disabled", function()
	assert(vim.g.loaded_node_provider == 0, "loaded_node_provider is " .. tostring(vim.g.loaded_node_provider))
end)

io.stdout:write(("\n%d passed, %d failed\n"):format(passed, #failures))
vim.cmd(#failures == 0 and "qa!" or "cq!")
