return {
  "stevearc/conform.nvim",
  opts = {
    formatters_by_ft = { markdown = { "prettier" } },
    format_on_save = function(bufnr)
      if vim.F.if_nil(vim.b[bufnr].autoformat, vim.g.autoformat, true) then
        return { timeout_ms = 500 }
      end
    end,
  },
}
