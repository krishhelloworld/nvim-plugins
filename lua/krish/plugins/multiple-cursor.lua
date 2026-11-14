return {
	{
		"brenton-leighton/multiple-cursors.nvim",
		version = "*",
		opts = {},

		keys = {
			{
				"<C-LeftMouse>",
				"<Cmd>MultipleCursorsMouseAddDelete<CR>",
				mode = { "n", "i" },
				desc = "Add/remove cursor with Ctrl+Click",
			},

			{
				"<C-j>",
				"<Cmd>MultipleCursorsAddDown<CR>",
				mode = { "n", "x" },
				desc = "Add cursor below",
			},

			{
				"<C-k>",
				"<Cmd>MultipleCursorsAddUp<CR>",
				mode = { "n", "x" },
				desc = "Add cursor above",
			},

			{
				"<C-Return>",
				"<Cmd>MultipleCursorsAddDelete<CR>",
				mode = "n",
				desc = "Add/remove cursor",
			},
			{
				"<leader>l",
				"<Cmd>MultipleCursorsLock<CR>",
				mode = { "n", "x" },
				desc = "Lock virtual cursors",
			},
			{
				"<leader>m",
				"<Cmd>MultipleCursorsAddVisualArea<CR>",
				mode = { "x" },
				desc = "Add cursors to selected lines",
			},
		},
	},
}
