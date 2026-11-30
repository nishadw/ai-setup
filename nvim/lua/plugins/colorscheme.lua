-- Match Ghostty: Catppuccin Mocha with a transparent background,
-- so the terminal's Liquid Glass shows through behind the editor.

-- Catppuccin's compiled cache can come back solid on startup, so clear the
-- background ourselves every time the theme is applied.
local clear = {
  "Normal", "NormalNC", "NormalFloat", "FloatBorder", "SignColumn",
  "EndOfBuffer", "LineNr", "FoldColumn", "StatusLine", "StatusLineNC",
  "NeoTreeNormal", "NeoTreeNormalNC", "SnacksNormal", "SnacksNormalNC",
}
vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "catppuccin*",
  callback = function()
    for _, group in ipairs(clear) do
      local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
      hl.bg = nil
      hl.ctermbg = nil
      vim.api.nvim_set_hl(0, group, hl)
    end
  end,
})

return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    opts = {
      flavour = "mocha",
      transparent_background = true,
      float = { transparent = true, solid = false },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "catppuccin" },
  },
}
