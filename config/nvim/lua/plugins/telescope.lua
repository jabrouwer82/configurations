function TypeHierarchyTelescope(kind)
  local pickers      = require("telescope.pickers")
  local finders      = require("telescope.finders")
  local conf         = require("telescope.config").values
  local actions      = require("telescope.actions")
  local action_state = require("telescope.actions.state")

  local row, col     = unpack(vim.api.nvim_win_get_cursor(0))
  local params       = {
    textDocument = vim.lsp.util.make_text_document_params(),
    position     = { line = row - 1, character = col },
  }

  vim.lsp.buf_request(0, "textDocument/prepareTypeHierarchy", params, function(err, items, ctx)
    if err or not items or #items == 0 then
      vim.notify("No type hierarchy found", vim.log.levels.INFO)
      return
    end

    local client = vim.lsp.get_client_by_id(ctx.client_id)
    if not client then
      vim.notify("LSP client not found", vim.log.levels.ERROR)
      return
    end

    local method    = "typeHierarchy/" .. kind
    local all_types = {}
    local remaining = #items

    for _, item in ipairs(items) do
      client:request(method, { item = item }, function(err2, types)
        remaining = remaining - 1
        if not err2 and types then
          vim.list_extend(all_types, types)
        end

        if remaining == 0 then
          vim.schedule(function()
            if #all_types == 0 then
              vim.notify("No " .. kind .. " found", vim.log.levels.INFO)
              return
            end

            local label = kind == "supertypes" and "Supertypes" or "Subtypes"

            pickers.new({}, {
              prompt_title    = label,
              finder          = finders.new_table({
                results = all_types,
                entry_maker = function(t)
                  local fname   = vim.uri_to_fname(t.uri)
                  local lnum    = t.selectionRange.start.line + 1
                  local col_num = t.selectionRange.start.character + 1
                  local display = t.name
                  if t.detail and t.detail ~= "" then
                    display = display .. " (" .. t.detail .. ")"
                  end
                  return {
                    value    = t,
                    display  = display,
                    ordinal  = t.name,
                    filename = fname,
                    lnum     = lnum,
                    col      = col_num,
                  }
                end,
              }),
              sorter          = conf.generic_sorter({}),
              previewer       = conf.qflist_previewer({}),
              attach_mappings = function(prompt_bufnr, _)
                actions.select_default:replace(function()
                  actions.close(prompt_bufnr)
                  local sel = action_state.get_selected_entry()
                  vim.cmd("edit " .. vim.fn.fnameescape(sel.filename))
                  vim.api.nvim_win_set_cursor(0, { sel.lnum, sel.col - 1 })
                  vim.cmd("normal! zz")
                end)
                return true
              end,
            }):find()
          end)
        end
      end)
    end
  end)
end

function GoToCenter(action)
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local params = {
    textDocument = vim.lsp.util.make_text_document_params(),
    position     = { line = row - 1, character = col },
  }
  local lsp_map = {
    lsp_definitions      = "textDocument/definition",
    lsp_implementations  = "textDocument/implementation",
    lsp_references       = "textDocument/references",
    lsp_type_definitions = "textDocument/typeDefinition",
  }
  local lsp_method = lsp_map[action]
  if not lsp_method then
    vim.notify("Unsupported method: " .. action, vim.log.levels.ERROR)
    return
  end
  vim.lsp.buf_request(0, lsp_method, params, function(err, result, ctx)
    if err then
      vim.notify("LSP error: " .. err.message, vim.log.levels.ERROR)
      return
    end
    if not result or vim.tbl_isempty(result) then
      vim.notify("No definitions found", vim.log.levels.INFO)
      return
    end
    if #result > 1 then
      vim.cmd('Telescope ' .. action)
    else
      local client = vim.lsp.get_client_by_id(ctx.client_id)
      if not client then
        vim.notify("LSP client not found; defaulting to utf-8 encoding", vim.log.levels.WARN)
        vim.lsp.util.show_document(result[1], "utf-8", { focus = true })
      else
        vim.lsp.util.show_document(result[1], client.offset_encoding, { focus = true })
      end
      vim.cmd('normal! zz')
    end
  end)
end

return {
  -- Fuzzy finder with great UI.
  'nvim-telescope/telescope.nvim',
  version = false,
  dependencies = {
    'nvim-lua/plenary.nvim',
    'softinio/scaladex.nvim',         -- Plugin for searching scaladex for packages
    'xiyaowong/telescope-emoji.nvim', -- Plugin for searching emojis
    {
      'sudormrfbin/cheatsheet.nvim',  -- Plugin for searching cheatsheets
      requires = {
        'nvim-lua/popup.nvim',
      }
    },
    {
      'nvim-telescope/telescope-fzf-native.nvim',
      build = 'make',
    },
    {
      'nvim-telescope/telescope-live-grep-args.nvim' -- Plugin for adding args to ripgrep searches
    }
  },
  keys = {
    -- Files and buffers
    { "<leader><space>", "<cmd>Telescope find_files hidden=true<cr>",                                                                                   mode = "n", desc = "Search files in current workspace" },
    { "<leader><cr>",    "<cmd>Telescope buffers sort_lastused=true sort_mru=true only_cwd=true<cr>",                                                   mode = "n", desc = "Search currently open buffers" },
    { "<leader><S-cr>",  "<cmd>Telescope buffers sort_lastused=true sort_mru=true<cr>",                                                                 mode = "n", desc = "Search currently open buffers" },
    -- I think I want to show the current buffer, but I'm not sure so I'm leaving this version that hides the current buffer in for now.
    -- { "<leader><cr>", "<cmd>Telescope buffers sort_lastused=true ignore_current_buffer=true sort_mru=true<cr>", mode = "n", desc = "Search currently open buffers" },
    { "<leader>h",       "<cmd>Telescope oldfiles cwd_only=true<cr>",                                                                                   mode = "n", desc = "Search recently opened files" },
    { "<leader>H",       "<cmd>Telescope oldfiles<cr>",                                                                                                 mode = "n", desc = "Search recently opened files" },
    { "<leader>f",       "<cmd>Telescope file_browser<CR>",                                                                                             mode = "n", desc = "Open Telescope file browser" },

    -- Vim stuff
    { "<leader>:",       "<cmd>Telescope command_history theme=dropdown<cr>",                                                                           mode = "n", desc = "Search command history" },
    { "<leader>::",      "<cmd>Telescope commands theme=dropdown<cr>",                                                                                  mode = "n", desc = "Search defined vim commands" },
    { "<leader>//",      "<cmd>Telescope search_history theme=dropdown<cr>",                                                                            mode = "n", desc = "Search vim search history" },
    { "<leader>m",       "<cmd>Telescope keymaps<cr>",                                                                                                  mode = "n", desc = "Search vim maps" },

    -- Git stuff
    { "<leader>g",       "<cmd>Telescope git_files<cr>",                                                                                                mode = "n", desc = "Search git changed files" },
    { "<leader>?",       "<cmd>Telescope git_bcommits<cr>",                                                                                             mode = "n", desc = "Search git commits for current buffer" },
    { "<leader>??",      "<cmd>Telescope git_commits<cr>",                                                                                              mode = "n", desc = "Search git commits for current project" },

    -- Other
    { "<leader><tab>",   "<cmd>Telescope spell_suggest theme=dropdown<cr>",                                                                             mode = "n", desc = "Search spelling corrections" },
    { "<leader>e",       "<cmd>Telescope emoji theme=dropdown<cr>",                                                                                     mode = "n", desc = "Search emojis (copied to clipboard" },
    { "<leader>cs",      "<cmd>Telescope cheatsheet theme=dropdown<cr>",                                                                                mode = "n", desc = "Search emojis (copied to clipboard)" },
    { "<leader>sd",      "<cmd>lua require'telescope'.extensions.scaladex.scaladex.search()<cr>",                                                       mode = "n", desc = "Search scaladex packages" },
    { "<leader>r",       function() require("telescope").extensions.live_grep_args.live_grep_args({ additional_args = { "--glob=!**/test/**", "--glob=!**/.test.scala" } }) end, mode = "n", desc = "Telescope grep current directory" },
    { "<leader>R",       function() require("telescope").extensions.live_grep_args.live_grep_args({}) end,                                                                     mode = "n", desc = "Telescope grep current directory" },
    { "<leader>l",       "<cmd>Telescope resume<cr>",                                                                                                   mode = "n", desc = "Resume last Telescope command" },

    -- LSP
    { "<space>d",        "<cmd>Telescope lsp_document_symbols<cr>",                                                                                     mode = "n", desc = "Search document symbols" },
    { "<space>s",        "<cmd>Telescope lsp_dynamic_workspace_symbols<cr>",                                                                            mode = "n", desc = "Search workspace symbols" },
    { "<space>a",        "<cmd>Telescope diagnostics root_dir=true<cr>",                                                                                mode = "n", desc = "Search lsp workspace diagnostics" },
    { "<space>b",        "<cmd>Telescope diagnostics bufnr=0<cr>",                                                                                      mode = "n", desc = "Search lsp buffer diagnostics" },
    { "<space>e",        "<cmd>Telescope diagnostics severity=E root_dir=true<cr>",                                                                     mode = "n", desc = "Search lsp workspace error diagnostics" },
    { "<space>w",        "<cmd>Telescope diagnostics severity=W root_dir=true<cr>",                                                                     mode = "n", desc = "Search lsp workspace warning diagnostics" },
    { "<space>ic",       "<cmd>Telescope lsp_incoming_calls<cr>",                                                                                       mode = "n", desc = "List all incoming calls" },
    { "<space>oc",       "<cmd>Telescope lsp_outgoing_calls<cr>",                                                                                       mode = "n", desc = "List all outgoing calls" },
    { "<space>tp",       function() TypeHierarchyTelescope("supertypes") end,                                                                           mode = "n", desc = "Show supertypes (parents) of current symbol" },
    { "<space>tc",       function() TypeHierarchyTelescope("subtypes") end,                                                                             mode = "n", desc = "Show subtypes (children) of current symbol" },
    { "<space>gr",       function() GoToCenter('lsp_references') end,                                                                                   mode = "n", desc = "Search references to current symbol" },
    { "<space>gd",       function() GoToCenter('lsp_definitions') end,                                                                                  mode = "n", desc = "Search lsp for definitions of current symbol" },
    { "<space>gi",       function() GoToCenter('lsp_implementations') end,                                                                              mode = "n", desc = "Search lsp for implementations of current symbol" },
    { "<space>gy",       function() GoToCenter('lsp_type_definitions') end,                                                                             mode = "n", desc = "Search lsp for type definitions of current symbol" },

  },
  config = function()
    local telescope = require("telescope")
    local actions = require("telescope.actions")
    local lga_actions = require("telescope-live-grep-args.actions")

    telescope.setup({
      defaults = {
        path_display = { "smart" },
        -- Adds trim and no-stats to defaults
        vimgrep_arguments = {
          "rg",
          "--color=never",
          "--no-heading",
          "--with-filename",
          "--line-number",
          "--column",
          "--smart-case",
          "--no-stats",
          "--trim",
        },
        mappings = {
          i = {
            -- Esc closes in insert mode instead of switching to normal mode.
            ["<esc>"] = "close",
            ["<C-u>"] = false,
            ["<CR>"] = actions.select_default + actions.center,
          },
        },
      },
      pickers = {
        oldfiles = {
          tiebreak = function(current_entry, existing_entry, _)
            return current_entry.index < existing_entry.index
          end
        },
      },
      extensions = {
        live_grep_args = {
          mappings = {
            i = {
              ['<C-k>'] = lga_actions.quote_prompt(),
              ['<C-i>'] = lga_actions.quote_prompt({ postfix = ' --iglob ' }),
              ['<C-t>'] = lga_actions.quote_prompt({ postfix = ' -t ' }),
              ['<C-S-t>'] = lga_actions.quote_prompt({ postfix = ' -T ' }),
              ['<leader>r'] = actions.to_fuzzy_refine,
            }
          }
        }
      }
    })
    telescope.load_extension("lsp_handlers")
    telescope.load_extension("emoji")
    telescope.load_extension("cheatsheet")
    telescope.load_extension("scaladex")
    telescope.load_extension("dap")
    telescope.load_extension('fzf')
    telescope.load_extension('live_grep_args')
  end,
}
