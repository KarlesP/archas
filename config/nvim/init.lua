-- Neovim config. Key maps and plugin choice follow ThePrimeagen's public setup
-- (https://github.com/ThePrimeagen/init.lua); templates and project generators are ARCHAS additions.
require("archas.set")
require("archas.remap")
require("archas.plugins")
require("archas.lsp")
require("archas.templates")
require("archas.projects")

vim.cmd.colorscheme("archas")
