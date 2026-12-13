-- Delete buffers without closing their windows.
vim.pack.add({
	{ src = "https://github.com/echasnovski/mini.bufremove" },
})

vim.keymap.set("n", "<leader>bd", function()
	require("mini.bufremove").delete(0, false)
end, { desc = "Delete Buffer" })

vim.keymap.set("n", "<leader>bD", function()
	require("mini.bufremove").delete(0, true)
end, { desc = "Delete Buffer (Force)" })

vim.keymap.set("n", "<leader>bo", "<cmd>%bd | e# | bd#<cr>", { desc = "Delete other buffers" })
