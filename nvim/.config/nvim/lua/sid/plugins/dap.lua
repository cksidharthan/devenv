-- Debugging is entirely keymap-driven here, so keep it off the startup path.

local pack = require('sid.pack')
local load_dap_view = require('sid.plugins.dap-view')
local dap_state = require('sid.dap_state')

local load_dap = pack.loader('dap', {
	'https://github.com/mfussenegger/nvim-dap',
	'https://github.com/leoluz/nvim-dap-go',
}, function()
	require('dap-go').setup()

  -- Only pull in dap-view once a real debug session is starting, and tear it down again once the session ends,
  -- instead of loading it on every keymap.
  local dap = require('dap')

  local function open_view()
    load_dap_view()
    require('dap-view').open()
  end

  local function close_view()
    if package.loaded['dap-view'] then
      require('dap-view').close()
    end
  end

  dap.listeners.before.attach['dap-view'] = open_view
  dap.listeners.before.launch['dap-view'] = open_view
  dap.listeners.before.event_terminated['dap-view'] = close_view
  dap.listeners.before.event_exited['dap-view'] = close_view

  -- Statusline spinner: the dc/dl/dR keymaps below turn it on; clear it once
  -- the adapter reports it's initialized, or the session dies before that.
  local function done_starting()
    dap_state.set(nil)
  end

  dap.listeners.after.event_initialized['dap-status'] = done_starting
  dap.listeners.before.event_terminated['dap-status'] = done_starting
  dap.listeners.before.event_exited['dap-status'] = done_starting
end)

local function with_dap(callback)
	return function()
		load_dap()
		callback(require('dap'))
	end
end

vim.keymap.set('n', '<leader>dR', with_dap(function (dap)
  dap_state.set('starting')
  dap.restart()
end), { desc = 'Debug session restart' })

vim.keymap.set('n', '<leader>dB', function()
	load_dap()
	require('dap').set_breakpoint(vim.fn.input('Breakpoint condition: '))
end, { desc = 'Breakpoint condition' })

vim.keymap.set('n', '<leader>db', with_dap(function(dap)
	dap.toggle_breakpoint()
end), { desc = 'Toggle breakpoint' })

vim.keymap.set('n', '<leader>dc', with_dap(function(dap)
	-- Only a fresh launch/attach counts as "starting" -- continuing past a
	-- breakpoint on an already-running session shouldn't flip the spinner on.
	if not dap.session() then
		dap_state.set('starting')
	end
	dap.continue()
end), { desc = 'Run or continue' })

vim.keymap.set('n', '<leader>dC', with_dap(function(dap)
	dap.run_to_cursor()
end), { desc = 'Run to cursor' })

vim.keymap.set('n', '<leader>dg', with_dap(function(dap)
	dap.goto_()
end), { desc = 'Goto line without executing' })

vim.keymap.set('n', '<leader>di', with_dap(function(dap)
	dap.step_into()
end), { desc = 'Step into' })

vim.keymap.set('n', '<leader>dj', with_dap(function(dap)
	dap.down()
end), { desc = 'Down stack frame' })

vim.keymap.set('n', '<leader>dk', with_dap(function(dap)
	dap.up()
end), { desc = 'Up stack frame' })

vim.keymap.set('n', '<leader>dl', with_dap(function(dap)
	dap_state.set('starting')
	dap.run_last()
end), { desc = 'Run last' })

vim.keymap.set('n', '<leader>do', with_dap(function(dap)
	dap.step_out()
end), { desc = 'Step out' })

vim.keymap.set('n', '<leader>dO', with_dap(function(dap)
	dap.step_over()
end), { desc = 'Step over' })

vim.keymap.set('n', '<leader>dP', with_dap(function(dap)
	dap.pause()
end), { desc = 'Pause' })

vim.keymap.set('n', '<leader>dr', with_dap(function(dap)
	dap.repl.toggle()
end), { desc = 'Toggle REPL' })

vim.keymap.set('n', '<leader>dS', with_dap(function(dap)
	dap.session()
end), { desc = 'Session' })

vim.keymap.set('n', '<leader>dt', with_dap(function(dap)
	dap.terminate()
end), { desc = 'Terminate' })

vim.keymap.set('n', '<leader>dw', with_dap(function()
	require('dap.ui.widgets').hover()
end), { desc = 'Inspect expression' })

