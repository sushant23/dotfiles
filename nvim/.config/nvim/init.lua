vim.api.nvim_create_autocmd("FileType", {
  pattern = { "DiffviewFiles", "DiffviewFileHistory" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
  end,
})

-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")

return {
  {
    "NeogitOrg/neogit",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "sindrets/diffview.nvim", -- Necessary for the integration
    },
    opts = {
      integrations = {
        diffview = true,
      },
    },
  },
}
