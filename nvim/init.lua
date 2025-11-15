vim.cmd.source("~/.config/nvim/.vimrc")
vim.opt.winborder = "rounded"

vim.pack.add({
	{ src = "https://github.com/neovim/nvim-lspconfig" },
	{ src = "https://github.com/L3MON4D3/LuaSnip" },
	{ src = "https://github.com/rafamadriz/friendly-snippets" },
	{ src = "https://github.com/Saghen/blink.cmp",               version = vim.version.range('1.0') },
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter" },
	{ src = "https://github.com/nvim-lua/plenary.nvim" }, -- dep
	{ src = "https://github.com/nvim-telescope/telescope.nvim" },
	{ src = "https://github.com/mikavilpas/yazi.nvim" },
	{ src = "https://github.com/vague2k/vague.nvim" },
	-- { src = "https://github.com/aznhe21/actions-preview.nvim" },
	-- { src = "https://github.com/nvim-telescope/telescope-ui-select.nvim" },
	-- { src = "https://github.com/LinArcX/telescope-env.nvim" },
	{ src = "https://github.com/lervag/vimtex" },
})

vim.g.vimtex_view_method = "zathura"
vim.g.maplocalleader = ","
-- vim.o.foldmethod = "expr"
vim.o.foldexpr = "vimtex#fold#level(v:lnum)"
vim.o.foldtext = "vimtex#fold#text()"
vim.o.foldlevel = 2

vim.lsp.enable({
	"lua_ls", "bashls", "basedpyright", "texlab", "marksman",
})
vim.diagnostic.config({
	-- virtual_text = true,
	-- virtual_lines = { current_line = true, }
})

require("luasnip.loaders.from_vscode").lazy_load()
require("blink.cmp").setup({
	signature = { enabled = true, },
	completion = {
		documentation = { auto_show = true, },
	},
})

require "nvim-treesitter.configs".setup({
	ensure_installed = { "lua", "vim", "vimdoc", "markdown", "markdown_inline", "bash", "python", },
	highlight = {
		enable = true,
		disable = { "latex", },
	},
})

local telescope = require("telescope")
telescope.setup({
	defaults = {
		path_display = { 'smart', },
	}
})
-- telescope.load_extension("ui-select")

require('yazi').setup({
	open_for_directories = true,
	yazi_floating_window_border = 'none',
	yazi_floating_window_winblend = 0,
})

vim.cmd.colorscheme("vague")

local map = vim.keymap.set
map({ "n" }, "<leader>e", ":Yazi toggle<CR>")

map({ "n" }, "<leader>f", ":Telescope find_files<CR>")
map({ "n" }, "<leader>g", ":Telescope live_grep<CR>")
map({ "n" }, "<leader>b", ":Telescope buffers<CR>")
map({ "n" }, "<leader>so", ":Telescope oldfiles<CR>")
map({ "n" }, "<leader>sm", ":Telescope man_pages<CR>")
map({ "n" }, "<leader>sd", ":Telescope registers<CR>")
map({ "n" }, "<leader>si", ":Telescope grep_string<CR>")  -- keep?
map({ "n" }, "<leader>sc", ":Telescope git_bcommits<CR>") -- keep?
map({ "n" }, "<leader>sh", ":Telescope help_tags<CR>")    -- keep?
map({ "n" }, "<leader>st", ":Telescope builtin<CR>")      -- keep?
-- map({ "n" }, "<leader>se", "<cmd>telescope env<cr>", { desc = "telescope tags" })
-- map({ "n" }, "<leader>sa", require("actions-preview").code_actions)
map({ "n" }, "grr", ":Telescope lsp_references<CR>")     -- grr

map({ "n", "v", "x" }, "<leader>lf", vim.lsp.buf.format) -- =G
