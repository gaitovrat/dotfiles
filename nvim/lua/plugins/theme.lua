-- Colorscheme + statusline
return {
  {
    "scottmckendry/cyberdream.nvim",
    lazy = false,
    priority = 1000,
    opts = { transparent = true, italic_comments = true, variant = "auto" },
    config = function(_, opts)
      vim.o.termguicolors = true
      require("cyberdream").setup(opts)
      vim.cmd.colorscheme("cyberdream")
    end,
  },
  {
    "nvim-lualine/lualine.nvim",
    lazy = false,
    opts = { options = { theme = "cyberdream", globalstatus = true } },
  },
}
