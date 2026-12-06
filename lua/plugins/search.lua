vim.pack.add({
	{ src = "https://github.com/MagicDuck/grug-far.nvim" },
})

require("grug-far").setup({})

vim.keymap.set("n", "<Space>sr", "<cmd>GrugFar<cr>", { desc = "[S]earch and [R]eplace in files" })
