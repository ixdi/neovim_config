-- Commenting is built in: gc{motion}, gcc and the gc text object (Nvim 0.10).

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
