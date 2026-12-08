-- Customize Mason

---@type LazySpec
return {
  -- Use mason-tool-installer for automatically installing Mason packages
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    opts = {
      ensure_installed = {
        -- Language servers
        "lua-language-server",
        "clangd",

        -- Formatters
        "stylua",
        "clang-format",
        "prettier",
      },
    },
  },
}
