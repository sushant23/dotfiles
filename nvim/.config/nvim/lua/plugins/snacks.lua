return {
  {
    "folke/snacks.nvim",
    config = function(_, opts)
      -- 1. Create an autocmd so highlights stick even if you change themes
      vim.api.nvim_create_autocmd("ColorScheme", {
        callback = function()
          vim.api.nvim_set_hl(0, "SnacksPickerPathHidden", { fg = "#76787b" })
          vim.api.nvim_set_hl(0, "SnacksPickerPathIgnored", { fg = "#4A4A4A", italic = true })
        end,
      })

      -- 2. Apply them immediately for the current session
      vim.api.nvim_set_hl(0, "SnacksPickerPathHidden", { fg = "#76787b" })
      vim.api.nvim_set_hl(0, "SnacksPickerPathIgnored", { fg = "#4A4A4A", italic = true })

      -- 3. Trigger the standard snacks setup with your opts
      require("snacks").setup(opts)
    end,
    opts = {
      image = {
        enabled = true,
        force = true, -- Forces rendering even if terminal detection is unsure
        doc = { inline = true },
      },
      picker = {
        sources = {
          explorer = {
            hidden = true,
            ignored = true,
            jump = {
              close = true,
            },
            layout = {
              preset = "default",
            },
          },

          grep = {
            case_sens = false,
            word_match = false,

            finder = function(opts, ctx)
              local list_extend = function(where, what)
                return vim.list_extend(vim.deepcopy(where), what)
              end

              local list_filter = function(where, what)
                return vim
                  .iter(where)
                  :filter(function(val)
                    return not vim.list_contains(what, val)
                  end)
                  :totable()
              end

              local case_arg = { "--case-sensitive" }
              local word_arg = { "-w" }

              opts.args = list_filter(opts.args or {}, case_arg)
              opts.args = list_filter(opts.args or {}, word_arg)

              if opts.case_sens then
                opts.args = list_extend(opts.args, case_arg)
              end

              if opts.word_match then
                opts.args = list_extend(opts.args, word_arg)
              end

              return require("snacks.picker.source.grep").grep(opts, ctx)
            end,

            actions = {
              toggle_live_case_sens = function(picker)
                picker.opts.case_sens = not picker.opts.case_sens

                local flags = {}
                if picker.opts.case_sens then
                  table.insert(flags, "C")
                end
                if picker.opts.word_match then
                  table.insert(flags, "W")
                end

                picker.title = "Grep " .. table.concat(flags, " ") .. ""
                picker:find()
              end,

              toggle_word_match = function(picker)
                picker.opts.word_match = not picker.opts.word_match

                local flags = {}
                if picker.opts.case_sens then
                  table.insert(flags, "C")
                end
                if picker.opts.word_match then
                  table.insert(flags, "W")
                end

                picker.title = "Grep " .. table.concat(flags, " ") .. ""
                picker:find()
              end,
            },

            win = {
              input = {
                keys = {
                  ["<M-c>"] = { "toggle_live_case_sens", mode = { "i", "n" } },
                  ["<M-w>"] = { "toggle_word_match", mode = { "i", "n" } },
                },
              },
            },
          },
        },
      },
    },
  },
}
