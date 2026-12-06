-- Build steps for vim.pack plugins.
--
-- vim.pack has no `build` key (that is lazy.nvim syntax and is ignored), so
-- plugins that ship native code need a PackChanged hook. The hook must exist
-- before vim.pack.add() installs the plugin, and a plugin installed before the
-- hook existed is never rebuilt, so `add` also builds when the artifact is
-- missing on disk.

local M = {}

local group = vim.api.nvim_create_augroup("config.pack.build", { clear = true })
local running = {}

---@param name string vim.pack plugin name
---@param path string plugin directory
---@param cmd string[] build command (argv)
local function run(name, path, cmd)
	if running[name] then
		return
	end
	running[name] = true
	vim.notify(("Building %s: %s"):format(name, table.concat(cmd, " ")), vim.log.levels.INFO)
	vim.system(cmd, { cwd = path, text = true }, function(result)
		running[name] = nil
		vim.schedule(function()
			if result.code == 0 then
				vim.notify(("Built %s"):format(name), vim.log.levels.INFO)
			else
				local output = vim.trim((result.stderr or "") .. "\n" .. (result.stdout or ""))
				vim.notify(("Building %s failed:\n%s"):format(name, output), vim.log.levels.ERROR)
			end
		end)
	end)
end

--- Rebuild `name` whenever vim.pack installs or updates it.
---@param name string
---@param cmd string[]
function M.on_change(name, cmd)
	vim.api.nvim_create_autocmd("PackChanged", {
		group = group,
		desc = "Build " .. name,
		callback = function(ev)
			local data = ev.data
			if data.spec.name == name and (data.kind == "install" or data.kind == "update") then
				run(name, data.path, cmd)
			end
		end,
	})
end

--- Build `name` now if `artifact` (relative to the plugin dir) does not exist.
---@param name string
---@param cmd string[]
---@param artifact string
function M.ensure_built(name, cmd, artifact)
	local ok, plugins = pcall(vim.pack.get, { name })
	local plugin = ok and plugins[1] or nil
	if plugin and not vim.uv.fs_stat(vim.fs.joinpath(plugin.path, artifact)) then
		run(name, plugin.path, cmd)
	end
end

--- Whether a build of `name` is in progress.
---@param name string
---@return boolean
function M.is_running(name)
	return running[name] == true
end

--- vim.pack.add() with build steps.
---@param specs (string|vim.pack.Spec)[] passed to vim.pack.add
---@param builds { name: string, cmd: string[], artifact: string }[]
function M.add(specs, builds)
	for _, b in ipairs(builds) do
		M.on_change(b.name, b.cmd)
	end
	vim.pack.add(specs)
	for _, b in ipairs(builds) do
		M.ensure_built(b.name, b.cmd, b.artifact)
	end
end

return M
