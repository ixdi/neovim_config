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

check("T5", "<Space>fr opens grug-far", function()
	local rhs = keymap("n", "<Space>fr").rhs or ""
	local cmd = rhs:match("^<[Cc][Mm][Dd]>(%w+)") or rhs:match("^:(%w+)")
	assert(cmd and vim.fn.exists(":" .. cmd) == 2, ("mapping runs unknown command %q"):format(rhs))
end)

check("T6", "todo-comments is set up", function()
	assert(require("todo-comments.config").loaded, "todo-comments setup() was never called")
end)

check("T7", ":PackUpdate with no args updates every plugin", function()
	local got = "not called"
	with_stub(vim.pack, "update", function(names)
		got = names
	end, function()
		vim.cmd("PackUpdate")
	end)
	assert(got == nil, "vim.pack.update got " .. vim.inspect(got))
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

io.stdout:write(("\n%d passed, %d failed\n"):format(passed, #failures))
vim.cmd(#failures == 0 and "qa!" or "cq!")
