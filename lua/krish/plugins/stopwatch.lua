local M = {}

local state = {
	running = false,
	elapsed = 0,
	started_at = 0,
	timer = nil,
}

local function get_elapsed()
	if state.running then
		return state.elapsed + (vim.uv.hrtime() - state.started_at) / 1e9
	end

	return state.elapsed
end

local function format_time(seconds)
	local h = math.floor(seconds / 3600)
	local m = math.floor((seconds % 3600) / 60)
	local s = math.floor(seconds % 60)

	return string.format("%02d:%02d:%02d", h, m, s)
end

function M.statusline()
	local time = format_time(get_elapsed())

	if state.running then
		return "● " .. time
	end

	return "○ " .. time
end

local function refresh()
	vim.schedule(function()
		vim.cmd("redrawstatus")
	end)
end

local function start_refresh()
	if not state.timer then
		state.timer = vim.uv.new_timer()
	end

	state.timer:start(0, 100, vim.schedule_wrap(refresh))
end

local function stop_refresh()
	if state.timer then
		state.timer:stop()
	end
end

function M.start()
	if state.running then
		return
	end

	state.started_at = vim.uv.hrtime()
	state.running = true
	start_refresh()
	refresh()
end

function M.pause()
	if not state.running then
		return
	end

	state.elapsed = get_elapsed()
	state.running = false
	stop_refresh()
	refresh()
end

function M.toggle()
	if state.running then
		M.pause()
	else
		M.start()
	end
end

function M.reset()
	state.elapsed = 0
	state.running = false

	if state.running then
		state.started_at = vim.uv.hrtime()
	end

	refresh()
end

function M.setup()
	vim.o.statusline = "%f %h%m%r %= %{luaeval(\"require('krish.plugins.stopwatch').statusline()\")} %l:%c %p%%"
	vim.keymap.set("n", "<leader>sw", M.toggle, {
		desc = "Stopwatch Start/Pause",
	})

	vim.keymap.set("n", "<leader>sr", M.reset, {
		desc = "Stopwatch Reset",
	})
end

return M
