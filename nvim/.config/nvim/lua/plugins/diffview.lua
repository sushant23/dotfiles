return {
  "sindrets/diffview.nvim",
  init = function()
    -- LazyVim's LSP plugin binds <leader>ca, <leader>co, <leader>cA, ... on LspAttach,
    -- which fires AFTER Diffview opens the buffer and clobbers Diffview's conflict keymaps.
    -- Re-apply them here so they win, while leaving LSP itself attached for diagnostics/hover.
    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("diffview_conflict_keymaps", { clear = true }),
      callback = function(args)
        if not vim.t.diffview_view_initialized then return end
        -- Snacks (used by LazyVim) debounces its LSP keymap setup by 100ms after
        -- LspAttach, so we must run AFTER that to keep our bindings on top.
        vim.defer_fn(function()
          if not vim.api.nvim_buf_is_valid(args.buf) then return end
          local ok, actions = pcall(require, "diffview.actions")
          if not ok then return end
          local function map(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = desc, nowait = true })
          end
          map("<leader>co", actions.conflict_choose("ours"),       "Diffview: choose OURS")
          map("<leader>ct", actions.conflict_choose("theirs"),     "Diffview: choose THEIRS")
          map("<leader>cb", actions.conflict_choose("base"),       "Diffview: choose BASE")
          map("<leader>ca", actions.conflict_choose("all"),        "Diffview: choose ALL")
          map("dx",         actions.conflict_choose("none"),       "Diffview: delete conflict region")
          map("<leader>cO", actions.conflict_choose_all("ours"),   "Diffview: choose OURS (file)")
          map("<leader>cT", actions.conflict_choose_all("theirs"), "Diffview: choose THEIRS (file)")
          map("<leader>cB", actions.conflict_choose_all("base"),   "Diffview: choose BASE (file)")
          map("<leader>cA", actions.conflict_choose_all("all"),    "Diffview: choose ALL (file)")
          map("dX",         actions.conflict_choose_all("none"),   "Diffview: delete conflict region (file)")
        end, 200)
      end,
    })
  end,
}
