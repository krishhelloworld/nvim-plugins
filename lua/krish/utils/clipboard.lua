local M = {}

local history = {}

local config = {
	max_history = 150,
	keymap = "<leader>ch",
	ditto_keymap = "<leader>cd",
	clear_keymap = "<leader>cc",
	delete_keymap = "<C-d>",
	sync_neovim = true,
	ditto_path = nil,
}

-- Add text to Neovim history
local function add_to_history(text)
	if not text or text == "" then
		return
	end

	-- Remove duplicates
	for i = #history, 1, -1 do
		if history[i] == text then
			table.remove(history, i)
		end
	end

	table.insert(history, 1, text)

	while #history > config.max_history do
		table.remove(history)
	end
end

-- Track Neovim yanks and deletes
local group = vim.api.nvim_create_augroup("KrishClipboardHistory", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
	group = group,

	callback = function()
		local event = vim.v.event

		if event.operator ~= "y" and event.operator ~= "d" then
			return
		end

		local text = table.concat(event.regcontents or {}, "\n")

		add_to_history(text)

		-- Sync Neovim clipboard to Windows / Ditto
		if config.sync_neovim and text ~= "" then
			vim.fn.setreg("+", event.regcontents, event.regtype)
		end
	end,
})

-- Telescope entry maker
local function make_entry(entry)
	local display = entry:gsub("\n", " ↵ ")
	display = display:gsub("\t", "    ")

	return {
		value = entry,
		display = display,
		ordinal = display,
	}
end

-- Open Neovim clipboard history
function M.show_history()
	local ok, telescope = pcall(require, "telescope.pickers")

	if not ok then
		vim.notify("Telescope is not installed", vim.log.levels.ERROR)
		return
	end

	if #history == 0 then
		vim.notify("Neovim clipboard history is empty", vim.log.levels.INFO)
		return
	end

	local finders = require("telescope.finders")
	local conf = require("telescope.config").values
	local actions = require("telescope.actions")
	local action_state = require("telescope.actions.state")
	local previewers = require("telescope.previewers")
	local putils = require("telescope.previewers.utils")

	-- Full clipboard preview
	local clipboard_previewer = previewers.new_buffer_previewer({
		title = "Clipboard Preview",

		define_preview = function(self, entry)
			local lines = vim.split(entry.value, "\n", { plain = true })

			vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, lines)

			putils.highlighter(self.state.bufnr, "text")
		end,
	})

	telescope
		.new({}, {
			prompt_title = " Clipboard History ",
			results_title = "Neovim Yanks & Deletes",

			finder = finders.new_table({
				results = history,
				entry_maker = make_entry,
			}),

			sorter = conf.generic_sorter({}),
			previewer = clipboard_previewer,

			layout_strategy = "horizontal",

			layout_config = {
				horizontal = {
					preview_width = 0.55,
				},
			},

			attach_mappings = function(prompt_bufnr)
				-- Paste selected entry
				actions.select_default:replace(function()
					local selection = action_state.get_selected_entry()

					if not selection then
						return
					end

					actions.close(prompt_bufnr)

					vim.schedule(function()
						vim.api.nvim_put(vim.split(selection.value, "\n", { plain = true }), "c", true, true)
					end)
				end)

				-- Delete selected entry
				vim.keymap.set("i", config.delete_keymap, function()
					local selection = action_state.get_selected_entry()

					if not selection then
						return
					end

					for i, value in ipairs(history) do
						if value == selection.value then
							table.remove(history, i)
							break
						end
					end

					actions.close(prompt_bufnr)

					vim.schedule(function()
						M.show_history()
					end)
				end, {
					buffer = prompt_bufnr,
					desc = "Delete clipboard entry",
				})

				return true
			end,
		})
		:find()
end

-- Find Ditto
local function find_ditto()
	if config.ditto_path and vim.fn.executable(config.ditto_path) == 1 then
		return config.ditto_path
	end

	local path = vim.fn.exepath("Ditto.exe")

	if path ~= "" then
		return path
	end

	local locations = {
		(vim.env.ProgramFiles or "C:\\Program Files") .. "\\Ditto\\Ditto.exe",

		(vim.env["ProgramFiles(x86)"] or "C:\\Program Files (x86)") .. "\\Ditto\\Ditto.exe",

		(vim.env.LOCALAPPDATA or "") .. "\\Programs\\Ditto\\Ditto.exe",
	}

	for _, location in ipairs(locations) do
		if vim.fn.filereadable(location) == 1 then
			return location
		end
	end

	return nil
end

-- Open Windows Ditto clipboard history
function M.show_ditto()
	local ditto = find_ditto()

	if not ditto then
		vim.notify("Ditto not found. Please install Ditto.", vim.log.levels.ERROR)
		return
	end

	vim.fn.jobstart({
		ditto,
		"/Open",
	}, {
		detach = true,
	})
end

-- Clear Neovim history only
function M.clear_history()
	history = {}

	vim.notify("Neovim clipboard history cleared", vim.log.levels.INFO)
end

-- Get Neovim history
function M.get_history()
	return vim.deepcopy(history)
end

-- Setup
function M.setup(opts)
	config = vim.tbl_deep_extend("force", config, opts or {})

	-- Telescope history
	vim.keymap.set("n", config.keymap, M.show_history, {
		desc = "Open Neovim Clipboard History",
		silent = true,
	})

	-- Ditto history
	vim.keymap.set("n", config.ditto_keymap, M.show_ditto, {
		desc = "Open Windows Ditto Clipboard History",
		silent = true,
	})

	-- Clear Neovim history
	vim.keymap.set("n", config.clear_keymap, M.clear_history, {
		desc = "Clear Neovim Clipboard History",
		silent = true,
	})
end

return M
