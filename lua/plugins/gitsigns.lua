local icons = require("config.defaults").icons.git

-- git signs highlights text that has changed since the list
-- git commit, and also lets you interactively stage & unstage
-- hunks in a commit.
--
vim.pack.add({
	{ src = "https://github.com/lewis6991/gitsigns.nvim", event = { "BufReadPre", "BufNewFile" } },
})

require("gitsigns").setup({
	signs = {
		add = { text = icons.add },
		change = { text = "▎" },
		delete = { text = icons.removed },
		topdelete = { text = "" },
		changedelete = { text = "▎" },
		untracked = { text = "▎" },
	},
	signcolumn = true, -- Toggle with `:Gitsigns toggle_signs`
	numhl = false,
	linehl = false,
	word_diff = false,
	watch_gitdir = { follow_files = true },
	auto_attach = true,
	attach_to_untracked = false,
	current_line_blame = false,
	current_line_blame_opts = {
		virt_text = true,
		virt_text_pos = "eol", -- 'eol' | 'overlay' | 'right_align'
		delay = 1000,
		ignore_whitespace = false,
		virt_text_priority = 100,
	},
	current_line_blame_formatter = "<author> • <date> • <summary>",
	sign_priority = 6,
	update_debounce = 100,
	status_formatter = nil, -- Use default
	max_file_length = 40000,
	preview_config = {
		-- Options passed to nvim_open_win
		border = "single",
		style = "minimal",
		relative = "cursor",
		row = 0,
		col = 1,
	},
	on_attach = function(bufnr)
		local gs = package.loaded.gitsigns

		local function map(mode, l, r, desc, opts)
			opts = vim.tbl_extend("force", opts or {}, { buffer = bufnr, desc = desc })
			vim.keymap.set(mode, l, r, opts)
		end

		-- Navigation: keep the built-in ]c / [c in diff mode
		local function nav(key, direction)
			return function()
				if vim.wo.diff then
					return key
				end
				vim.schedule(function()
					gs.nav_hunk(direction)
				end)
				return "<Ignore>"
			end
		end
		map("n", "]c", nav("]c", "next"), "Next hunk", { expr = true })
		map("n", "[c", nav("[c", "prev"), "Prev hunk", { expr = true })

		-- Actions (stage_hunk on a staged hunk unstages it)
		map("n", "<leader>ghs", gs.stage_hunk, "Stage / unstage hunk")
		map("n", "<leader>ghr", gs.reset_hunk, "Reset hunk")
		map("v", "<leader>ghs", function()
			gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
		end, "Stage / unstage lines")
		map("v", "<leader>ghr", function()
			gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
		end, "Reset lines")
		map("n", "<leader>ghS", gs.stage_buffer, "Stage buffer")
		map("n", "<leader>ghR", gs.reset_buffer, "Reset buffer")
		map("n", "<leader>ghp", gs.preview_hunk, "Preview hunk")
		map("n", "<leader>ghb", function()
			gs.blame_line({ full = true })
		end, "Blame line")
		map("n", "<leader>gtb", gs.toggle_current_line_blame, "Toggle line blame")
		map("n", "<leader>ghd", gs.diffthis, "Diff against index")
		map("n", "<leader>ghD", function()
			gs.diffthis("~")
		end, "Diff against last commit")
		map("n", "<leader>gtd", gs.preview_hunk_inline, "Preview hunk inline (deleted lines)")

		-- Text object
		map({ "o", "x" }, "gih", ":<C-U>Gitsigns select_hunk<CR>", "Select hunk")
	end,
})
