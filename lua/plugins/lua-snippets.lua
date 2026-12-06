-- snippets

-- LuaSnip's regex transformations need the jsregexp C module, built with
-- `make install_jsregexp` on install/update, and at startup if it is missing.
require("config.pack").add({
	{ src = "https://github.com/L3MON4D3/LuaSnip" },
	{ src = "https://github.com/rafamadriz/friendly-snippets" },
}, {
	{ name = "LuaSnip", cmd = { "make", "install_jsregexp" }, artifact = "deps/luasnip-jsregexp.so" },
})

require("luasnip.loaders.from_vscode").lazy_load()
require("luasnip.loaders.from_snipmate").lazy_load()

require("luasnip").setup({
	history = true,
	delete_check_events = "TextChanged",
})
