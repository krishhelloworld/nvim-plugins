--i want code for the copy paste register , to know all the copied and to selete one and paste it .

vim.env.CC = "gcc"

require("krish.core")
require("krish.lazy")
vim.cmd.colorscheme("tokyonight")
vim.g.python3_host_prog = "C:\\Users\\gupta\\AppData\\Local\\Python\\bin\\python.exe"
-- vim.opt.autochdir = true

vim.opt.tags = "./tags;,tags"
vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.breakindent = true
vim.opt.showbreak = "↳ "
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlights" })
vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], { noremap = true })
vim.keymap.set("t", "<C-h>", [[<C-\><C-n><C-w>h]], { silent = true })
vim.keymap.set("t", "<C-j>", [[<C-\><C-n><C-w>j]], { silent = true })
vim.keymap.set("t", "<C-k>", [[<C-\><C-n><C-w>k]], { silent = true })
vim.keymap.set("t", "<C-l>", [[<C-\><C-n><C-w>l]], { silent = true })
--new line under this cursor
vim.keymap.set("n", "m", "i<CR><Esc>", {
	desc = "Insert newline at cursor",
})
vim.keymap.set("n", "M", "A<CR><Esc>", {
	desc = "Insert newline below cursor",
})
vim.keymap.set("n", "<A-x>", function()
	local current = vim.api.nvim_get_current_buf()
	vim.cmd("bnext")
	vim.cmd("bdelete " .. current)
end, { desc = "Delete buffer and switch to next" })
vim.keymap.set("n", "<M-9>", ":bn<CR>", { desc = "Next buffer" })
vim.keymap.set("n", "<M-0>", ":bp<CR>", { desc = "Previous buffer" }) -- Don't show mode twice
vim.keymap.set("n", "g==G", function()
	require("conform").format({
		async = false,
		timeout_ms = 2000,
	})
end, { desc = "Format with Conform" })
-- vim.keymap.set({ "n", "t" }, "<C-\\>", toggle_terminal, {
-- 	desc = "Toggle Terminal in Current Directory",
-- })
vim.api.nvim_set_hl(0, "Folded", {
	bg = "NONE",
})
vim.api.nvim_create_autocmd("ColorScheme", {
	callback = function()
		vim.api.nvim_set_hl(0, "@markup.heading.1.markdown", {
			bg = "#000000",
			fg = "#cba6f7",
			bold = true,
		})
	end,
})
local terminal_buf = nil
local terminal_win = nil

function toggle_terminal()
	if terminal_win and vim.api.nvim_win_is_valid(terminal_win) then
		vim.api.nvim_win_close(terminal_win, true)
		terminal_win = nil
		return
	end

	if terminal_buf and vim.api.nvim_buf_is_valid(terminal_buf) then
		vim.cmd("botright split")
		vim.api.nvim_win_set_buf(0, terminal_buf)
	else
		vim.cmd("botright split | terminal")
		terminal_buf = vim.api.nvim_get_current_buf()
	end

	terminal_win = vim.api.nvim_get_current_win()
	vim.cmd("startinsert")
end

-- vim.api.nvim_create_autocmd("FileType", {
-- 	pattern = "markdown",
-- 	callback = function(args)
-- 		vim.keymap.set("n", "gd", function()
-- 			local line = vim.api.nvim_get_current_line()
-- 			local col = vim.api.nvim_win_get_cursor(0)[2] + 1

-- 			-- Find Markdown links: [text](file.md)
-- 			for start_pos, path in line:gmatch("()%]%(([^)#]+)") do
-- 				local link_start = start_pos - #path - 1
-- 				local link_end = start_pos + #path + 1

-- 				if col >= link_start and col <= link_end then
-- 					local target = vim.fs.normalize(vim.fs.joinpath(vim.fn.expand("%:p:h"), path))

-- 					vim.cmd("edit " .. vim.fn.fnameescape(target))
-- 					return
-- 				end
-- 			end

-- 			vim.lsp.buf.definition()
-- 		end, {
-- 			buffer = args.buf,
-- 			desc = "Open Markdown link",
-- 		})
-- 	end,
-- })

-- Oil.nvim + Neovim global directory synchronization
local folder_tracker_group = vim.api.nvim_create_augroup("FolderTracker", { clear = true })

local last_dir = nil

local function sync_global_directory()
	-- Only run inside Oil
	if vim.bo.filetype ~= "oil" then
		return
	end

	local oil = require("oil")
	local current_dir = oil.get_current_dir()

	if not current_dir then
		return
	end

	current_dir = vim.fs.normalize(current_dir)

	-- Avoid unnecessary directory changes
	if current_dir == last_dir then
		return
	end

	last_dir = current_dir

	-- Change Neovim's GLOBAL working directory
	vim.api.nvim_set_current_dir(current_dir)

	print("" .. current_dir)
end

-- Detect Oil navigation and directory changes
vim.api.nvim_create_autocmd("BufEnter", {
	group = folder_tracker_group,
	pattern = "*",
	callback = function(args)
		if vim.bo[args.buf].filetype == "oil" then
			sync_global_directory()
		end
	end,
})

-- Detect returning to previous Oil buffers
vim.api.nvim_create_autocmd("BufWinEnter", {
	group = folder_tracker_group,
	pattern = "*",
	callback = function(args)
		if vim.bo[args.buf].filetype == "oil" then
			sync_global_directory()
		end
	end,
})

local function set_wezterm_markdown_background(enabled)
	local value = enabled and "1" or "0"
	local encoded = vim.base64.encode(value)
	local sequence = "\027]1337;SetUserVar=NVIM_MARKDOWN=" .. encoded .. "\007"

	-- This sequence must reach WezTerm's terminal parser.
	-- Do not use vim.notify() for this.
	io.stdout:write(sequence)
	io.stdout:flush()
end

vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	callback = function()
		set_wezterm_markdown_background(true)
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "*",
	callback = function(args)
		if args.match ~= "markdown" then
			set_wezterm_markdown_background(false)
		end
	end,
})
--
-- Customize comment colors only
vim.api.nvim_set_hl(0, "Comment", {
	fg = "#bababa",
	italic = true,
})

vim.api.nvim_set_hl(0, "@comment", {
	fg = "#bababa",
	italic = true,
})
-- Git Blame colors
vim.api.nvim_set_hl(0, "GitSignsCurrentLineBlame", {
	fg = "#eb0000",
	italic = true,
})

-- telescope tags
local builtin = require("telescope.builtin")

-- Global variable to hold your manually assigned project root path
local manual_project_root = nil

local function setup_ctags_and_search()
	-- 1. Ask for the root path if it hasn't been set yet
	if not manual_project_root then
		local chosen_path = vim.fn.input("Enter project root directory path: ", vim.fn.getcwd(), "dir")

		if chosen_path and chosen_path ~= "" then
			manual_project_root = vim.fn.fnamemodify(chosen_path, ":p:h")
		else
			print("\nCancelled. Cannot index tags without a root folder path.")
			return
		end
	end

	-- 2. Direct Neovim's built-in tag engine to the absolute path of the root tags file
	vim.opt.tags = manual_project_root .. "/tags"

	print("\nIndexing project tags at manual root: " .. manual_project_root)

	-- 3. Construct the ctags command with all flags inline (NO files created!)
	local ctags_cmd = {
		"ctags",
		"-R",
		"--exclude=node_modules",
		"--exclude=.git",
		"--exclude=dist",
		"--exclude=build",
		"--tag-relative=yes",
		".",
	}

	-- 4. Run ctags inside the manual root directory
	vim.fn.jobstart(ctags_cmd, {
		cwd = manual_project_root,
		on_exit = function(_, exit_code)
			if exit_code == 0 then
				-- 5. Open Telescope pointing precisely to the root tag file
				builtin.tags({ ctags_file = manual_project_root .. "/tags" })
			else
				print("\nError: ctags failed. Make sure universal-ctags is installed.")
			end
		end,
	})
end

-- Keymaps
vim.keymap.set("n", "<leader>tg", setup_ctags_and_search, { desc = "Manual-setup ctags and search project tags" })

-- Safe Buffer Tags wrapper: Ensures Neovim is tracking the tags path before launching picker
vim.keymap.set("n", "<leader>tb", function()
	if manual_project_root then
		vim.opt.tags = manual_project_root .. "/tags"
	end
	builtin.current_buffer_tags()
end, { desc = "Telescope Buffer Tags" })

-- Clear root cache manual switch
vim.keymap.set("n", "<leader>tr", function()
	manual_project_root = nil
	print("Project root path cleared!")
end, { desc = "Reset manual project root tag cache" })
-- clipboard history lua
require("krish.utils.clipboard").setup({
	max_history = 150,

	keymap = "<leader>ch",
	ditto_keymap = "<leader>cd",
	clear_keymap = "<leader>cc",

	sync_neovim = true,
})
-- stopwatch lua shortcut key
require("krish.utils.stopwatch").setup()
