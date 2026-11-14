return {
	-- ==========================================
	-- FUGITIVE
	-- ==========================================
	{
		"tpope/vim-fugitive",

		config = function()
			-- Open Git status in a new tab
			vim.keymap.set("n", "<M-g>g", function()
				vim.cmd("tab Git")
			end, {
				desc = "Fugitive Git Status",
			})

			-- Custom Fugitive keymaps
			local myFugitive = vim.api.nvim_create_augroup("myFugitive", { clear = true })

			vim.api.nvim_create_autocmd("FileType", {
				group = myFugitive,
				pattern = "fugitive",

				callback = function(ev)
					local opts = {
						buffer = ev.buf,
						remap = false,
					}

					-- Git Push
					vim.keymap.set(
						"n",
						"<M-g>P",
						function()
							vim.cmd.Git("push")
						end,
						vim.tbl_extend("force", opts, {
							desc = "Git Push",
						})
					)

					-- Git Pull with Rebase
					vim.keymap.set(
						"n",
						"<M-g>f",
						function()
							vim.cmd.Git({ "pull", "--rebase" })
						end,
						vim.tbl_extend("force", opts, {
							desc = "Git Pull Rebase",
						})
					)

					-- Set Upstream Branch
					vim.keymap.set(
						"n",
						"<M-g>T",
						":Git push -u origin ",
						vim.tbl_extend("force", opts, {
							desc = "Set Upstream Branch",
						})
					)
				end,
			})
		end,
	},

	-- ==========================================
	-- GITSIGNS
	-- ==========================================

	{
		"lewis6991/gitsigns.nvim",
		event = { "BufReadPre", "BufNewFile" },

		opts = {
			current_line_blame = false,

			current_line_blame_opts = {
				virt_text = true,
				virt_text_pos = "eol",
				delay = 300,
				ignore_whitespace = false,
			},

			current_line_blame_formatter = "  <author>, <author_time:%d-%m-%Y> • <abbrev_sha>",

			current_line_blame_formatter_nc = "  Not committed yet",

			current_line_blame_format = "<author>, <author_time:%Y-%m-%d> • <summary>",

			on_attach = function(bufnr)
				local gs = require("gitsigns")

				local function map(mode, lhs, rhs, desc)
					vim.keymap.set(mode, lhs, rhs, {
						buffer = bufnr,
						desc = desc,
						remap = false,
					})
				end

				-- Navigation
				map("n", "]h", gs.next_hunk, "Next Hunk")
				map("n", "[h", gs.prev_hunk, "Previous Hunk")

				-- Stage / Reset
				map("n", "<M-g>s", gs.stage_hunk, "Stage Hunk")
				map("n", "<M-g>r", gs.reset_hunk, "Reset Hunk")

				-- Visual Stage / Reset
				map("v", "<M-g>s", function()
					gs.stage_hunk({
						vim.fn.line("."),
						vim.fn.line("v"),
					})
				end, "Stage Selected Hunk")

				map("v", "<M-g>r", function()
					gs.reset_hunk({
						vim.fn.line("."),
						vim.fn.line("v"),
					})
				end, "Reset Selected Hunk")

				-- Whole Buffer
				map("n", "<M-g>S", gs.stage_buffer, "Stage Buffer")
				map("n", "<M-g>R", gs.reset_buffer, "Reset Buffer")

				-- Undo Stage
				map("n", "<M-g>u", gs.undo_stage_hunk, "Undo Stage Hunk")

				-- Preview
				map("n", "<M-g>p", gs.preview_hunk, "Preview Hunk")

				-- ==========================================
				-- BLAME
				-- ==========================================

				-- Full Git Blame in a new tab
				map("n", "<M-g>b", function()
					vim.cmd("tab split")
					vim.cmd("Git blame")
				end, "Git Blame (New Tab)")

				-- Toggle inline blame in current file
				map("n", "<M-g>B", function()
					gs.toggle_current_line_blame()
				end, "Toggle Inline Blame")

				-- Diff
				map("n", "<M-g>d", gs.diffthis, "Diff This")

				map("n", "<M-g>D", function()
					gs.diffthis("~")
				end, "Diff This ~")

				-- Text Object
				map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", "Select Git Hunk")
			end,
		},
	},

	-- ==========================================
	-- LAZYGIT
	-- ==========================================
	{
		"kdheepak/lazygit.nvim",

		enabled = true,

		cmd = {
			"LazyGit",
			"LazyGitConfig",
			"LazyGitCurrentFile",
			"LazyGitFilter",
			"LazyGitFilterCurrentFile",
		},

		dependencies = {
			"nvim-lua/plenary.nvim",
		},

		keys = {
			{
				"<leader>lg",
				"<cmd>LazyGit<cr>",
				desc = "Open LazyGit",
			},
		},
	},

	-- ==========================================
	-- GIT WORKTREE
	-- ==========================================
	{
		"ThePrimeagen/git-worktree.nvim",

		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvim-telescope/telescope.nvim",
		},

		config = function()
			local gitworktree = require("git-worktree")

			gitworktree.setup()

			require("telescope").load_extension("git_worktree")

			-- List Git Worktrees
			vim.keymap.set("n", "<leader>wl", function()
				require("telescope").extensions.git_worktree.git_worktrees()
			end, {
				desc = "List Git Worktrees",
			})

			-- Create Git Worktree
			vim.keymap.set("n", "<leader>wc", function()
				require("telescope").extensions.git_worktree.create_git_worktree()
			end, {
				desc = "Create Git Worktree",
			})
		end,
	},
}
