vim.keymap.set("n", "<leader>pr", function()
  -- Expand the current buffer's path ('%') relative to the CWD (':.') and copy to the '+' register
  vim.fn.setreg("+", vim.fn.expand("%:."))
  vim.notify("Copied relative path: " .. vim.fn.expand("%:."))
end, { desc = "Copy relative path to clipboard" })

_G.startup_cwd = vim.fn.getcwd()
vim.keymap.set("n", "<leader>gP", function()
  local cwd = _G.startup_cwd

  Snacks.picker({
    title = "Git Repos in " .. vim.fn.fnamemodify(cwd, ":t"),
    finder = "proc",
    cmd = "find",
    args = { cwd, "-maxdepth", "3", "-type", "d", "-name", ".git", "-prune" },
    transform = function(item)
      local repo_path = item.text:gsub("/%.git$", "")
      -- BOTH are needed: path for Neogit, file for the Snacks picker logic
      item.path = repo_path
      item.file = repo_path
      item.text = vim.fn.fnamemodify(repo_path, ":.")
      return item
    end,
    confirm = function(picker, item)
      picker:close()
      if not (item and item.path) then return end
      local repo_name = vim.fn.fnamemodify(item.path, ":t")
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "NeogitStatus",
        once = true,
        callback = function(args)
          vim.b[args.buf].neogit_repo_name = repo_name
        end,
      })
      require("neogit").open({ cwd = item.path })
    end,
  })
end, { desc = "Neogit (Repos in CWD)" })
