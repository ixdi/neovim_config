-- Fancier statusline
vim.pack.add({
	{ src = "https://github.com/nvim-lualine/lualine.nvim" },
	{ src = "https://github.com/AndreM222/copilot-lualine" },
	{ src = "https://github.com/folke/noice.nvim.git" },
})

local icons = require("config.defaults").icons
require("lualine").setup({
	options = {
		theme = "nordic",
		globalstatus = true,
		icons_enabled = true,
		disabled_filetypes = { statusline = { "dashboard" } },
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = { "branch" },
		lualine_c = {
			{
				"copilot",
			},
			{
				"diagnostics",
				symbols = {
					error = icons.diagnostics.Error,
					warn = icons.diagnostics.Warn,
					info = icons.diagnostics.Info,
					hint = icons.diagnostics.Hint,
				},
			},
			{
				"filetype",
				icon_only = true,
				separator = "",
				padding = { left = 1, right = 0 },
			},
			{
				"filename",
				path = 1,
				symbols = {
					modified = "  ",
					readonly = "",
					unnamed = "",
				},
			}, -- stylua: ignore
		},
		lualine_x = {
      -- stylua: ignore
      {
        function()
          return require("noice").api.status.command.get()
        end,
        cond = function()
          return package.loaded["noice"] and
              require("noice").api.status.command
              .has()
        end
      }, -- stylua: ignore
			{
				function()
					return require("noice").api.status.mode.get()
				end,
				cond = function()
					return package.loaded["noice"] and require("noice").api.status.mode.has()
				end,
			}, -- stylua: ignore
			-- {
			-- 	function()
			-- 		return "  " .. require("dap").status()
			-- 	end,
			-- 	cond = function()
			-- 		return package.loaded["dap"] and require("dap").status() ~= ""
			-- 	end,
			-- },
			{
				"diff",
				symbols = {
					added = icons.git.added,
					modified = icons.git.modified,
					removed = icons.git.removed,
				},
			},
			{
				-- Indentation style and width, e.g. "spaces:2" or "tabs:4".
				function()
					local kind = vim.bo.expandtab and "spaces" or "tabs"
					return ("%s:%d"):format(kind, vim.fn.shiftwidth())
				end,
			},
			{ "encoding" },
			{ "filetype" },
		},
		lualine_y = {
			{
				"progress",
				separator = " ",
				padding = { left = 1, right = 0 },
			},
			{ "location", padding = { left = 0, right = 1 } },
		},
		lualine_z = {
			function()
				return " " .. os.date("%R")
			end,
		},
	},
	extensions = {},
})
