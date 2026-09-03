-- Shared debug-session status for the statusline.
--
-- Kept dependency-free (no `require('dap')`) so chadrc.lua's statusline module
-- -- loaded well before plugins/init.lua -- and lua/sid/plugins/dap.lua can both
-- reach it without forcing nvim-dap to load just to read a status flag.

local M = {}

-- nil while idle, 'starting' while a launch/attach is in flight.
M.status = nil

local frames = { '⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏' }
local frame = 1
local timer = nil

function M.spinner()
	return frames[frame]
end

local function tick()
	frame = (frame % #frames) + 1
	pcall(vim.cmd.redrawstatus)
end

function M.set(status)
	if M.status == status then
		return
	end
	M.status = status

	if status == 'starting' then
		if not timer then
			timer = assert(vim.uv.new_timer())
			timer:start(0, 80, vim.schedule_wrap(tick))
		end
	elseif timer then
		timer:stop()
		timer:close()
		timer = nil
		frame = 1
		pcall(vim.cmd.redrawstatus)
	end
end

return M
