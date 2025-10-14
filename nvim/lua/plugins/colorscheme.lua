-- https://github.com/Asthestarsfalll/img2art

-- https://github.com/metalelf0/black-metal-theme-neovim
return {
  "metalelf0/black-metal-theme-neovim",
  lazy = false,
  priority = 1000,
  config = function()
    require("black-metal").setup({
      -- optional configuration here
      theme = "immortal",
      -- Can be one of: 'light' | 'dark', or set via vim.o.background
      variant = "dark",
      -- If true, enable the vim terminal colors
      term_colors = true,
      -- Don't set background
      transparent = true,
   })
    require("black-metal").load()
  end,
}
-- return { 'https://gitlab.com/shmerl/neogotham.git',
--     lazy = false, -- to make sure it's loaded on startup
--     priority = 1000, -- to load before other plugins
--     config = function()
--       require("neogotham").setup({
--         oldgotham = true,
--       })
--       vim.o.background = "dark"
--       vim.cmd.colorscheme("neogotham")
--     end,
-- }
