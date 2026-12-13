-- mini.files is the directory explorer: turn off the built-in directory
-- browser (Nvim 0.13) and netrw, which runtime/plugin/netrwPlugin.vim still
-- loads by default unless these are set.
vim.g.loaded_nvim_dir_plugin = 1
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_node_provider = 0
