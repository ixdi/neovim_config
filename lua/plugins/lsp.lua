-- Brief aside: **What is LSP?**
--
-- LSP is an initialism you've probably heard, but might not understand what it is.
--
-- LSP stands for Language Server Protocol. It's a protocol that helps editors
-- and language tooling communicate in a standardized fashion.
--
-- In general, you have a "server" which is some tool built to understand a particular
-- language (such as `gopls`, `lua_ls`, `rust_analyzer`, etc.). These Language Servers
-- (sometimes called LSP servers, but that's kind of like ATM Machine) are standalone
-- processes that communicate with some "client" - in this case, Neovim!
--
-- LSP provides Neovim with features like:
--  - Go to definition
--  - Find references
--  - Autocompletion
--  - Symbol Search
--  - and more!
--
-- Thus, Language Servers are external tools that must be installed separately from
-- Neovim. This is where `mason` and related plugins come into play.
--
-- If you're wondering about lsp vs treesitter, you can check out the wonderfully
-- and elegantly composed help section, `:help lsp-vs-treesitter`

--Default keymaps
vim.keymap.set("n", "gf", vim.lsp.buf.references, { desc = "Show references" }) -- show definition, references
vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Show definition" }) -- got to declaration
vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { desc = "Show declaration" }) -- got to declaration
vim.keymap.set("n", "gi", vim.lsp.buf.implementation, { desc = "Show implementation" }) -- go to implementation
vim.keymap.set("n", "gs", vim.lsp.buf.signature_help, { desc = "Show signature help" }) -- show signature help
vim.keymap.set("n", "<leader><leader>", vim.lsp.buf.hover, { desc = "Hover" })
-- keymap.set("n", "gt", vim.lsp.buf.type_definition, opts) -- show signature help
-- keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts) -- see available code actions
vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Smart rename" }) -- smart rename
-- keymap.set("n", "[d", "<cmd>lua vim.diagnostic.jump({count=-1, float=true})<CR>", opts) -- jump to previous diagnostic in buffer
-- keymap.set("n", "]d", "<cmd>lua vim.diagnostic.jump({count=1, float=true})<CR>", opts) -- jump to next diagnostic in buffer
-- keymap.set("n", "K", vim.lsp.buf.hover, opts) -- show documentation for what is under cursor

-- Main LSP Configuration
vim.pack.add({
	{ src = "https://github.com/neovim/nvim-lspconfig" },
	{ src = "https://github.com/mason-org/mason.nvim" },
	{ src = "https://github.com/mason-org/mason-lspconfig.nvim" },
	{ src = "https://github.com/RubixDev/mason-update-all.git" },
})

local icons_default = require("config.defaults").icons

vim.diagnostic.config({
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = icons_default.diagnostics.Error,
			[vim.diagnostic.severity.WARN] = icons_default.diagnostics.Warn,
			[vim.diagnostic.severity.INFO] = icons_default.diagnostics.Info,
			[vim.diagnostic.severity.HINT] = icons_default.diagnostics.Hint,
		},
		texthl = {
			[vim.diagnostic.severity.ERROR] = "Error",
			[vim.diagnostic.severity.WARN] = "Error",
			[vim.diagnostic.severity.HINT] = "Hint",
			[vim.diagnostic.severity.INFO] = "Info",
		},
		numhl = {
			[vim.diagnostic.severity.ERROR] = "",
			[vim.diagnostic.severity.WARN] = "",
			[vim.diagnostic.severity.HINT] = "",
			[vim.diagnostic.severity.INFO] = "",
		},
	},
	virtual_text = true,
	virtual_lines = false,
})

require("mason").setup({
	ui = {
		icons = {
			package_installed = "✓",
			package_pending = "➜",
			package_uninstalled = "✗",
		},
	},
})

local servers = {
	"bashls",
	"biome",
	"cucumber_language_server",
	"docker_compose_language_service",
	"dockerls",
	"eslint",
	"intelephense",
	"jsonls",
	"lua_ls",
	"markdown_oxide",
	"marksman",
	"pylsp",
	"ruff",
	"rust_analyzer",
	"stylua",
	"superhtml",
	"tailwindcss",
	"ts_ls",
}

-- Filetypes Neovim can detect (what :checkhealth vim.lsp checks against).
local function known_filetypes()
	local known = {}
	for _, ft in ipairs(vim.fn.getcompletion("", "filetype")) do
		known[ft] = true
	end
	local function add(value)
		local ft = type(value) == "table" and value[1] or value
		if type(ft) == "string" then
			known[ft] = true
		end
	end
	local registry = vim.filetype.inspect()
	vim.iter(pairs(registry.extension)):each(function(_, v)
		add(v)
	end)
	vim.iter(pairs(registry.filename)):each(function(_, v)
		add(v)
	end)
	for _, mappings in pairs(registry.pattern) do
		vim.iter(pairs(mappings)):each(function(_, v)
			add(v)
		end)
	end
	return known
end

-- Server configs list filetypes Neovim never sets (e.g. "mdx", "ejs",
-- "superhtml"). They can never match a buffer and only make :checkhealth warn,
-- so keep the ones Neovim detects.
local known = known_filetypes()
for _, name in ipairs(servers) do
	local filetypes = (vim.lsp.config[name] or {}).filetypes
	if filetypes then
		local kept = vim.tbl_filter(function(ft)
			return known[ft]
		end, filetypes)
		if #kept < #filetypes then
			vim.lsp.config(name, { filetypes = kept })
		end
	end
end

require("mason-lspconfig").setup({ automatic_enable = servers })

require("mason-update-all").setup()

vim.api.nvim_create_autocmd("User", {
	pattern = "MasonUpdateAllComplete",
	callback = function()
		print("Mason update finished")
	end,
})

-- vim.api.nvim_create_autocmd("LspAttach", {
-- 	callback = function(args)
-- 		local bufnr = args.buf
-- 		local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
--
-- 		-- Native LSP completion
-- 		if client:supports_method("textDocument/completion") then
-- 			vim.lsp.completion.enable(true, client.id, bufnr, { autotrigger = true })
-- 		end
-- 	end,
-- })
