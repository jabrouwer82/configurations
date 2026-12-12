local vim = vim

return {
  {
    "kristijanhusak/vim-dadbod-ui",
    dependencies = {
      { "tpope/vim-dadbod",                     lazy = true },
      { "kristijanhusak/vim-dadbod-completion", ft = { "sql", "mysql", "plsql" }, lazy = true },
    },
    cmd = {
      "DBUI",
      "DBUIToggle",
      "DBUIAddConnection",
      "DBUIFindBuffer",
    },
    init = function()
      vim.g.db_ui_use_nerd_fonts = 1
      -- vim.g.db_ui_execute_on_save = 0

      -- Make a lua/secrets/dadbod.lua and have it return a table like:
      -- return {
      --   name = "asdf",
      --   url = "qwer",
      -- },
      local dadbodSecrets = "secrets.dadbod"
      local function load_dbs()
        package.loaded[dadbodSecrets] = nil

        local ok, config = pcall(require, dadbodSecrets)
        if not ok then
          return
        end

        vim.g.dbs = config
      end
      local function loadAndRefresh()
        load_dbs()
        vim.api.nvim_feedkeys(
          vim.api.nvim_replace_termcodes("<Plug>(DBUI_Redraw)", true, false, true),
          "n",
          false
        )
      end

      load_dbs()

      vim.api.nvim_create_user_command("DbuiLoad", load_dbs, { desc = "Reload dadbod config and set vim.g.dbs" })
      vim.api.nvim_create_user_command(
        "DbuiRefresh",
        loadAndRefresh,
        { desc = "Reload dadbod config, set vim.g.dbs, and refresh DBUI" }
      )

      vim.api.nvim_create_autocmd("FileType", {
        pattern = "dbui",
        callback = function()
          -- loadAndRefresh()
          vim.keymap.set(
            "n",
            "R",
            loadAndRefresh,
            { buffer = true, desc = "Reload dbs config and redraw DBUI" }
          )
        end,
      })
    end,
  },
}
