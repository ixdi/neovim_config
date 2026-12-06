-- LuaSnip and friendly-snippets are added by plugins/lua-snippets.lua,
-- which init.lua loads first.
vim.pack.add({
	{ src = "https://github.com/saghen/blink.lib" },
	{ src = "https://github.com/saghen/blink.cmp" },
})

local cmp = require("blink.cmp")

cmp.build():wait(60000)

cmp.setup({
	-- 'default' (recommended) for mappings similar to built-in completions (C-y to accept)
	-- 'super-tab' for mappings similar to vscode (tab to accept)
	-- 'enter' for enter to accept
	-- 'none' for no mappings
	--
	-- All presets have the following mappings:
	-- C-space: Open menu or open docs if already open
	-- C-n/C-p or Up/Down: Select next/previous item
	-- C-e: Hide menu
	-- C-k: Toggle signature help (if signature.enabled = true)
	--
	-- See :h blink-cmp-config-keymap for defining your own keymap
	keymap = {
		preset = "none",
		["<Esc>"] = { "cancel", "fallback" },
		["<C-y>"] = { "select_and_accept", "fallback" },
		["<Up>"] = { "select_prev", "fallback" },
		["<Down>"] = { "select_next", "fallback" },
		["<C-k>"] = { "show_signature", "hide_signature", "fallback" },
	},

	appearance = {
		-- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
		-- Adjusts spacing to ensure icons are aligned
		nerd_font_variant = "mono",
		use_nvim_cmp_as_default = true,
	},

	completion = {
		keyword = { range = "full" },
		documentation = {
			auto_show = true,
			auto_show_delay_ms = 500,
		},
		menu = {
			auto_show = true,
		},
		-- Display a preview of the selected item on the current line
		ghost_text = { enabled = true },
	},

	signature = { enabled = true },

	-- Expand snippets with LuaSnip so its vscode/snipmate loaders are used.
	snippets = { preset = "luasnip" },

	-- Default list of enabled providers defined so that you can extend it
	-- elsewhere in your config, without redefining it, due to `opts_extend`
	sources = {
		default = { "lsp", "snippets", "path", "buffer" },
	},

	-- (Default) Rust fuzzy matcher for typo resistance and significantly better performance
	-- You may use a lua implementation instead by using `implementation = "lua"` or fallback to the lua implementation,
	-- when the Rust fuzzy matcher is not available, by using `implementation = "prefer_rust"`
	--
	-- See the fuzzy documentation for more information
	fuzzy = {
		implementation = "rust",
		-- prebuilt_binaries = {
		-- 	download = false, -- Automatically download prebuilt binaries when installing the plugin
		-- 	ignore_version_mismatch = true, -- Ignore version mismatch when using prebuilt binaries
		-- },
	},
})
