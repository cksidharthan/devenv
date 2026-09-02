local pack = require('sid.pack')

local load_outline = pack.loader('outline', {
  'https://github.com/hedyhli/outline.nvim',
}, function()
  require('outline').setup({
  })
end)

pack.command('Outline', load_outline, { nargs = '*', desc = 'Open Outline to view the Package Outline' })

vim.keymap.set('n', '<leader>o', function()
  load_outline()
  vim.cmd('Outline')
end, { desc = 'Open Outline to view the Package Outline' })
