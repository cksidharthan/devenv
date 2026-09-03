local pack = require('sid.pack')

local load_dap_view = pack.loader('dap-view', {
	'https://github.com/igorlfs/nvim-dap-view',
	-- 'https://github.com/nvim-neotest/nvim-nio',
	'https://github.com/mfussenegger/nvim-dap',
}, function()
	require('dap-view').setup({
    winbar = {
      sections = { "repl", "scopes", "watches", "exceptions", "breakpoints", "threads" },
      default_section = "repl",
      controls = {
        enabled = true,
      },
    }
  })
end)

vim.keymap.set('n', '<leader>du', function()
  load_dap_view()
	require('dap-view').toggle()
end, { desc = 'Toggle Dap View' })

return load_dap_view
