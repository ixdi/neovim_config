-- Comments are integreated into neovim using the
-- gc operator (Normal and Visual mode) to toggle comments.
-- gcc for toggling comments in current line (basically a convenient gc_ remap).
-- Also, of course, dot-repeat, [count] support, etc.

vim.pack.add({
	{ src = "https://github.com/nvim-mini/mini.comment" },
})

require("mini.comment").setup({
	-- No need to copy this inside `setup()`. Will be used automatically.
	-- Options which control module behavior
	options = {
		-- Function to compute custom 'commentstring' (optional)
		custom_commentstring = nil,

		-- Whether to ignore blank lines when commenting
		ignore_blank_line = false,

		-- Whether to ignore blank lines in actions and textobject
		start_of_line = false,

		-- Whether to force single space inner padding for comment parts
		pad_comment_parts = true,
	},

	-- Module mappings. Use `''` (empty string) to disable one.
	mappings = {
		-- Toggle comment (like `gcip` - comment inner paragraph) for both
		-- Normal and Visual modes
		comment = "gc",

		-- Toggle comment on current line
		comment_line = "gcc",

		-- Toggle comment on visual selection
		comment_visual = "gc",

		-- Define 'comment' textobject (like `dgc` - delete whole comment block)
		-- Works also in Visual mode if mapping differs from `comment_visual`
		textobject = "gc",
	},

	-- Hook functions to be executed at certain stage of commenting
	hooks = {
		-- Before successful commenting. Does nothing by default.
		pre = function() end,
		-- After successful commenting. Does nothing by default.
		post = function() end,
	},
})

-- Finds and lists all of the TODO, HACK, BUG, etc comment
-- in your project and loads them into a browsable list.

vim.pack.add({
	{
		src = "https://github.com/folke/todo-comments.nvim",
		cmd = { "TodoTelescope" },
		event = { "BufReadPost", "BufNewFile" },
	},
})

require("todo-comments").setup()

vim.keymap.set("n", "<leader>tcn", function()
	require("todo-comments").jump_next()
end, { desc = "Next todo comment" })
vim.keymap.set("n", "<leader>ct", "<cmd>TodoTelescope<cr>", { desc = "Todo" })
vim.keymap.set("n", "<leader>cT", "<cmd>TodoTelescope keywords=TODO,FIX,FIXME<cr>", { desc = "Todo/Fix/Fixme" })
