-- 	-- Uses multiple cursors to edit text in multiple places at once.

vim.pack.add({
	{ src = "https://github.com/jake-stewart/multicursor.nvim", branch = "1.0" },
})

local mc = require("multicursor-nvim")
mc.setup()

-- Add or skip cursor above/below the main cursor.
vim.keymap.set({ "n", "x" }, "<leader><up>", function()
	mc.lineAddCursor(-1)
end, { desc = "Add cursor above" })
vim.keymap.set({ "n", "x" }, "<leader><down>", function()
	mc.lineAddCursor(1)
end, { desc = "Add cursor below" })
vim.keymap.set({ "n", "x" }, "<leader><C-up>", function()
	mc.lineSkipCursor(-1)
end, { desc = "Skip line above" })
vim.keymap.set({ "n", "x" }, "<leader><C-down>", function()
	mc.lineSkipCursor(1)
end, { desc = "Skip line below" })

-- Add or skip adding a new cursor by matching word/selection
vim.keymap.set({ "n", "x" }, "<C-n>", function()
	mc.matchAddCursor(1)
end)
vim.keymap.set({ "n", "x" }, "<C-k>", function()
	mc.matchSkipCursor(1)
end)
-- vim.keymap.set({ "n", "x" }, "<C-S-n>", function()
-- 	mc.matchAddCursor(-1)
-- end)
-- vim.keymap.set({ "n", "x" }, "<C-S-k>", function()
-- 	mc.matchSkipCursor(-1)
-- end)
-- Add a cursor for all matches of cursor word/selection in the document.
vim.keymap.set({ "n", "x" }, "<C-a>", mc.matchAllAddCursors)

-- Add and remove cursors with control + left click.
vim.keymap.set("n", "<c-leftmouse>", mc.handleMouse)
vim.keymap.set("n", "<c-leftdrag>", mc.handleMouseDrag)
vim.keymap.set("n", "<c-leftrelease>", mc.handleMouseRelease)

-- Disable and enable cursors.
vim.keymap.set({ "n", "x" }, "<c-q>", mc.toggleCursor)

-- Mappings defined in a keymap layer only apply when there are
-- multiple cursors. This lets you have overlapping mappings.
mc.addKeymapLayer(function(layerSet)
	-- Select a different cursor as the main one.
	layerSet({ "n", "x" }, "<left>", mc.prevCursor)
	layerSet({ "n", "x" }, "<right>", mc.nextCursor)

	-- Delete the main cursor.
	layerSet({ "n", "x" }, "<leader>x", mc.deleteCursor)

	-- Enable and clear cursors using escape.
	layerSet("n", "<esc>", function()
		if not mc.cursorsEnabled() then
			mc.enableCursors()
		else
			mc.clearCursors()
		end
	end)
end)

-- Customize how cursors look.
vim.api.nvim_set_hl(0, "MultiCursorCursor", { reverse = true })
vim.api.nvim_set_hl(0, "MultiCursorVisual", { link = "Visual" })
vim.api.nvim_set_hl(0, "MultiCursorSign", { link = "SignColumn" })
vim.api.nvim_set_hl(0, "MultiCursorMatchPreview", { link = "Search" })
vim.api.nvim_set_hl(0, "MultiCursorDisabledCursor", { reverse = true })
vim.api.nvim_set_hl(0, "MultiCursorDisabledVisual", { link = "Visual" })
vim.api.nvim_set_hl(0, "MultiCursorDisabledSign", { link = "SignColumn" })
