vim.pack.add({ "https://github.com/attilarepka/header.nvim" })

require("header").setup({
	allow_autocmds = true,
	file_name = true,
	file_full_path = false,
	author = nil,
	project = nil,
	date_created = true,
	date_created_fmt = "%Y-%m-%d %H:%M:%S",
	date_modified = true,
	date_modified_fmt = "%Y-%m-%d %H:%M:%S",
	line_separator = "------",
	use_block_header = false,
	copyright_text = {
		"Copyright (c) 2026 Sergi Cortés",
		"Paited Apps S.L",
		"All rights reserved.",
	},
	license_from_file = false,
	author_from_git = false,
	file_name_label = nil,
	author_label = nil,
	project_label = nil,
	date_created_label = nil,
	date_modified_label = nil,
})

vim.keymap.set("n", "<leader>hh", function()
	require("header").add_header()
end, { desc = "Add file header" })
-- see supported licenses below, method handles case-insensitively
vim.keymap.set("n", "<leader>hm", function()
	require("header").add_license_header("mit")
end, { desc = "Add MIT license header" })
