return {
  settings = {
    Lua = {
      runtime = {
        -- Tell the language server which version of Lua you're using (most likely LuaJIT in the case of Neovim)
        version = "LuaJIT",
      },
      diagnostics = {
        enable = true,
        -- Get the language server to recognize the `vim` global
        globals = { "vim" },
        groupFileStatus = {
          ambiguity = "Any",
          await = "Any",
          codestyle = "Any",
          conventions = "Any",
          duplicate = "Any",
          global = "Any",
          luadoc = "Any",
          redefined = "Any",
          strict = "Any",
          strong = "Any",
          ["type-check"] = "Any",
          unbalanced = "Any",
          unused = "Any",
        },

        -- Turn on diagnostics that are "None" by default, on all files
        neededFileStatus = {
          ["type-check"] = "Any",
          ["strict"] = "Any",
          ["strong"] = "Any",
          ["await-in-sync"] = "Any",
          ["codestyle-check"] = "Any",
          ["global-element"] = "Any",
          ["incomplete-signature-doc"] = "Any",
          ["missing-global-doc"] = "Any",
          ["missing-local-export-doc"] = "Any",
          ["name-style-check"] = "Any",
          ["no-unknown"] = "Any",
          ["not-yieldable"] = "Any",
          ["spell-check"] = "Any",
        },
      },
      hint = {
        enable = true,
        setType = true,
        paramType = true,
        paramName = "All",
      },
      -- Make the server aware of Neovim runtime files
      workspace = {
        library = {
          vim.api.nvim_get_runtime_file("", true),
          "${3rd}/luv/library",
        },
        checkThirdParty = false,
      },
    },
  },
}
