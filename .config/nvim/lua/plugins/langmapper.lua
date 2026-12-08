return {
  {
    "Wansmer/langmapper.nvim",
    lazy = false,
    priority = 1000, -- load before other plugins
    config = function()
      -- Map Russian keys to English equivalents for basic commands (hjkl, dd, ciw, etc.)
      local function escape(str)
        local escape_chars = [[;,."|\]]
        return vim.fn.escape(str, escape_chars)
      end

      local en = [[`qwertyuiop[]asdfghjkl;'zxcvbnm]]
      local ru = [[ёйцукенгшщзхъфывапролджэячсмить]]
      local en_shift = [[~QWERTYUIOP{}ASDFGHJKL:"ZXCVBNM<>]]
      local ru_shift = [[ËЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮ]]

      vim.opt.langmap = vim.fn.join({
        escape(ru_shift) .. ";" .. escape(en_shift),
        escape(ru) .. ";" .. escape(en),
      }, ",")

      -- Automatically translate AstroNvim and plugin keymaps
      require("langmapper").setup({
        hack_keymap = true,
      })
    end,
  },
}
