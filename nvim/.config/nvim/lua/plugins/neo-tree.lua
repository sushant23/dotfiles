return {
  "nvim-neo-tree/neo-tree.nvim",
  opts = {
    filesystem = {
      filtered_items = {
        visible = true, -- When true, it allows hidden items to be shown
        hide_dotfiles = false,
        hide_gitignored = false,
      },
    },
  },
}
