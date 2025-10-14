return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-tree/nvim-web-devicons", -- optional, but recommended
    },
    lazy = false, -- neo-tree will lazily load itself
    config = function()
      -- set keymaps
      local keymap = vim.keymap -- for conciseness

      keymap.set('n', '<leader>fe', '<cmd>Neotree toggle<cr>', { desc = 'Toggle File Explorer' })
    end,
  }
}
