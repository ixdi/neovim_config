vim.pack.add({
	{ src = "https://github.com/windwp/nvim-autopairs" },
})

require("nvim-autopairs").setup({
	enabled = function()
		return true
	end, -- control if auto-pairs should be enabled when attaching to a buffer
	disable_filetype = { "TelescopePrompt", "spectre_panel", "snacks_picker_input" },
	disable_in_macro = true, -- disable when recording or executing a macro
	disable_in_visualblock = false, -- disable when insert after visual block mode
	disable_in_replace_mode = true,
	ignored_next_char = [=[[%w%%%'%[%"%.%`%$]]=],
	enable_moveright = true,
	enable_afterquote = true, -- add bracket pairs after quote
	enable_check_bracket_line = true, --- check bracket in same line
	enable_bracket_in_quote = true, --
	enable_abbr = false, -- trigger abbreviation
	break_undo = true, -- switch for basic rule break undo sequence
	check_ts = true, -- use treesitter to check for a pair
	map_cr = true,
	map_bs = true, -- map the <BS> key
	map_c_h = false, -- Map the <C-h> key to delete a pair
	map_c_w = false, -- map <c-w> to delete a pair if possible
})

-- Auto-close and rename HTML/XML tags
vim.pack.add({
	{ src = "https://github.com/windwp/nvim-ts-autotag" },
})

require("nvim-ts-autotag").setup({
	opts = {
		-- Defaults
		enable_close = true, -- Auto close tags
		enable_rename = true, -- Auto rename pairs of tags
		enable_close_on_slash = true, -- Auto close on trailing </
	},
	-- Also override individual filetype configs, these take priority.
	-- Empty by default, useful if one of the "opts" global settings
	-- doesn't work well in a specific filetype
	per_filetype = {
		--[[ ["html"] = {
		enable_close = false,
	}, ]]
	},
})
