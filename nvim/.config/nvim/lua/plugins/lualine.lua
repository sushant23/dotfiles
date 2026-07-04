return {
  "nvim-lualine/lualine.nvim",
  opts = function(_, opts)
    local function hide_on_neogit(orig_cond)
      return function()
        if vim.bo.filetype == "NeogitStatus" then return false end
        return orig_cond == nil or orig_cond()
      end
    end

    for i, component in ipairs(opts.sections.lualine_c) do
      if type(component) == "string" or type(component) == "function" then
        opts.sections.lualine_c[i] = { component, cond = hide_on_neogit(nil) }
      else
        component.cond = hide_on_neogit(component.cond)
      end
    end

    table.insert(opts.sections.lualine_c, 1, {
      function()
        return " " .. (vim.b.neogit_repo_name or "")
      end,
      cond = function()
        return vim.bo.filetype == "NeogitStatus" and vim.b.neogit_repo_name ~= nil
      end,
    })
  end,
}
