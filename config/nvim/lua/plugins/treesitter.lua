return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    opts = {
      modules = {},
      highlight = { enable = true },
      incremental_selection = { enable = true },
      indent = { enable = true },
    },
    init = function()
      require('nvim-treesitter').install({
        "bash",
        "hocon",
        "json5",
        "lua",
        "scala",
        "vim",
        "vimdoc",
        "yaml",
      })
      vim.api.nvim_create_autocmd("FileType", {
        callback = function()
          pcall(vim.treesitter.start)
          vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end,
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    init = function()
      -- Disable entire built-in ftplugin mappings to avoid conflicts.
      -- See https://github.com/neovim/neovim/tree/master/runtime/ftplugin for built-in ftplugins.
      vim.g.no_plugin_maps = true

      -- Select
      vim.keymap.set({ "v", "o" }, "af", function()
        require "nvim-treesitter-textobjects.select".select_textobject("@function.outer", "textobjects")
      end, { desc = "Select treesitter outer function"})
      vim.keymap.set({ "v", "o" }, "if", function()
        require "nvim-treesitter-textobjects.select".select_textobject("@function.inner", "textobjects")
      end, { desc = "Select treesitter inner function"})
      vim.keymap.set({ "v", "o" }, "ac", function()
        require "nvim-treesitter-textobjects.select".select_textobject("@class.outer", "textobjects")
      end, { desc = "Select treesitter outer class"})
      vim.keymap.set({ "v", "o" }, "ic", function()
        require "nvim-treesitter-textobjects.select".select_textobject("@class.inner", "textobjects")
      end, { desc = "Select treesitter inner class"})

      -- Swap
      vim.keymap.set("n", ">p", function()
        require("nvim-treesitter-textobjects.swap").swap_next "@parameter.inner"
      end, { desc = "Swap previous parameter treesitter"})
      vim.keymap.set("n", "<p", function()
        require("nvim-treesitter-textobjects.swap").swap_previous "@parameter.outer"
      end, { desc = "Swap next parameter treesitter"})

      -- Move
      vim.keymap.set({ "n", "v", "o" }, ">f", function()
        require("nvim-treesitter-textobjects.move").goto_next_start("@function.outer", "textobjects")
      end, { desc = "Go to next function start treesitter" })
      vim.keymap.set({ "n", "v", "o" }, "]c", function()
        require("nvim-treesitter-textobjects.move").goto_next_start("@class.outer", "textobjects")
      end, { desc = "Go to next class start treesitter" })
      vim.keymap.set({ "n", "v", "o" }, ">F", function()
        require("nvim-treesitter-textobjects.move").goto_next_end("@function.outer", "textobjects")
      end, { desc = "Go to next function end treesitter" })
      vim.keymap.set({ "n", "v", "o" }, "]C", function()
        require("nvim-treesitter-textobjects.move").goto_next_end("@class.outer", "textobjects")
      end, { desc = "Go to next class end treesitter" })
      vim.keymap.set({ "n", "v", "o" }, "<f", function()
        require("nvim-treesitter-textobjects.move").goto_previous_start("@function.outer", "textobjects")
      end, { desc = "Go to previous function start treesitter" })
      vim.keymap.set({ "n", "v", "o" }, "[c", function()
        require("nvim-treesitter-textobjects.move").goto_previous_start("@class.outer", "textobjects")
      end, { desc = "Go to previous class start treesitter" })
      vim.keymap.set({ "n", "v", "o" }, "<F", function()
        require("nvim-treesitter-textobjects.move").goto_previous_end("@function.outer", "textobjects")
      end, { desc = "Go to previous function end treesitter" })
      vim.keymap.set({ "n", "v", "o" }, "[C", function()
        require("nvim-treesitter-textobjects.move").goto_previous_end("@class.outer", "textobjects")
      end, { desc = "Go to previous class end treesitter" })
      vim.keymap.set({ "n", "x", "o" }, "]i", function()
        require("nvim-treesitter-textobjects.move").goto_next_start("@conditional.outer", "textobjects")
      end, { desc = "Go to next conditional start treesitter" })
      vim.keymap.set({ "n", "x", "o" }, "[i", function()
        require("nvim-treesitter-textobjects.move").goto_previous_start("@conditional.outer", "textobjects")
      end, { desc = "Go to next conditional start treesitter" })
      vim.keymap.set({ "n", "x", "o" }, "]I", function()
        require("nvim-treesitter-textobjects.move").goto_next_end("@conditional.outer", "textobjects")
      end, { desc = "Go to next conditional start treesitter" })
      vim.keymap.set({ "n", "x", "o" }, "[I", function()
        require("nvim-treesitter-textobjects.move").goto_previous_end("@conditional.outer", "textobjects")
      end, { desc = "Go to next conditional start treesitter" })
      vim.keymap.set({ "n", "v", "o" }, "]l", function()
        require("nvim-treesitter-textobjects.move").goto_next_start({"@loop.inner", "@loop.outer"}, "textobjects")
      end, { desc = "Go to next loop start treesitter" })
      vim.keymap.set({ "n", "v", "o" }, "[l", function()
        require("nvim-treesitter-textobjects.move").goto_previous_start({"@loop.inner", "@loop.outer"}, "textobjects")
      end, { desc = "Go to previous loop start treesitter" })
      vim.keymap.set({ "n", "v", "o" }, "]L", function()
        require("nvim-treesitter-textobjects.move").goto_next_end({"@loop.inner", "@loop.outer"}, "textobjects")
      end, { desc = "Go to next loop end treesitter" })
      vim.keymap.set({ "n", "v", "o" }, "[L", function()
        require("nvim-treesitter-textobjects.move").goto_previous_end({"@loop.inner", "@loop.outer"}, "textobjects")
      end, { desc = "Go to previous loop end treesitter" })
      -- You can also use captures from other query groups like `locals.scm` or `folds.scm`
      -- vim.keymap.set({ "n", "x", "o" }, "]s", function()
      --   require("nvim-treesitter-textobjects.move").goto_next_start("@local.scope", "locals")
      -- end)
      -- vim.keymap.set({ "n", "x", "o" }, "]z", function()
      --   require("nvim-treesitter-textobjects.move").goto_next_start("@fold", "folds")
      -- end)


      -- Go to either the start or the end, whichever is closer.
      -- Use if you want more granular movements
      -- vim.keymap.set({ "n", "x", "o" }, "]d", function()
      --   require("nvim-treesitter-textobjects.move").goto_next("@conditional.outer", "textobjects")
      -- end)
      -- vim.keymap.set({ "n", "x", "o" }, "[d", function()
      --   require("nvim-treesitter-textobjects.move").goto_previous("@conditional.outer", "textobjects")
      -- end)
    end,
    opts = {
      select = {
        lookahead = true,
        selection_modes = {
          ['@parameter.outer'] = 'v',
          ['@function.outer'] = 'V',
          ['@class.outer'] = 'V',
        },
      },
      move = {
        set_jumps = true,
      },
    },
  },
  {
    -- Shows context at top of screen for long function blocks
    "nvim-treesitter/nvim-treesitter-context",
    branch = "master",
    opts = {
      enable = true,
      max_lines = 12,
      patterns = {
        default = { "object", "class", "function", "method" },
      },
    },
  },
  "JoosepAlviste/nvim-ts-context-commentstring",
}
