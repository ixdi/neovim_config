-- Compatibility for plugins that still call APIs deprecated in Neovim 0.13/0.14.
--
-- The latest upstream of these plugins still calls them (checked 2026-12-13):
--   vim.F.if_nil                         plenary, telescope, LuaSnip, nvim-web-devicons,
--                                        telescope-fzf-native, telescope-ui-select
--   vim.treesitter.get_captures_at_pos   gitsigns, render-markdown, todo-comments
--   vim.uri_from_bufnr                   nvim-lspconfig
--
-- Each shim is the same implementation Neovim uses, minus the vim.deprecate()
-- call, so :checkhealth stays clean and the plugins keep working when Neovim
-- 0.15 removes the old names. A shim is only installed when its replacement
-- exists. Remove an entry once the plugins above stop calling it.

if vim.nonnil then
	vim.F.if_nil = vim.nonnil
end

if vim.uri and vim.uri.from_buf then
	-- Bypass the metatable alias that reports the deprecation.
	rawset(vim, "uri_from_bufnr", vim.uri.from_buf)
end

if vim.treesitter.get_captures then
	---@param buf integer
	---@param row integer
	---@param col integer
	vim.treesitter.get_captures_at_pos = function(buf, row, col)
		return vim.treesitter.get_captures(buf, { row, col })
	end
end
