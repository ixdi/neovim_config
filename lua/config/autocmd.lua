-- vim.api.nvim_create_autocmd("LspAttach", {
-- 	callback = function(ev)
-- 		local client = vim.lsp.get_client_by_id(ev.data.client_id)
-- 		if not client then
-- 			return
-- 		end
-- 		if client:supports_method("textDocument/completion") then
-- 			vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
-- 		end
-- 	end,
-- })

-- Package management commands
local function complete_packages()
	return vim.iter(vim.pack.get())
		:map(function(pack)
			return pack.spec.name
		end)
		:totable()
end

vim.api.nvim_create_user_command("PackUpdate", function(info)
	-- An empty list would update nothing; nil means every plugin.
	local names = #info.fargs > 0 and info.fargs or nil
	vim.pack.update(names, { force = info.bang })
end, {
	desc = "Update packages",
	nargs = "*",
	bang = true,
	complete = complete_packages,
})

vim.api.nvim_create_user_command("PackDelete", function(info)
	vim.pack.del(info.fargs, { force = info.bang })
end, {
	desc = "Delete packages",
	nargs = "+",
	bang = true,
	complete = complete_packages,
})

-- vim.pack keeps the lockfile in step with what is installed, so a plugin
-- removed from the config stays in the lockfile until it is deleted from disk.
vim.api.nvim_create_user_command("PackClean", function()
	local unused = vim.iter(vim.pack.get())
		:filter(function(plugin)
			return not plugin.active
		end)
		:map(function(plugin)
			return plugin.spec.name
		end)
		:totable()
	table.sort(unused)
	if #unused == 0 then
		vim.notify("No unused packages", vim.log.levels.INFO)
		return
	end
	local msg = "Delete packages the config does not add?\n\n" .. table.concat(unused, "\n")
	if vim.fn.confirm(msg, "&Yes\n&No", 2) == 1 then
		vim.pack.del(unused)
	end
end, { desc = "Delete installed packages the config does not add" })
