return {
	{
		"gbprod/yanky.nvim",

		opts = {
			ring = {
				history_length = 100,
				storage = "shada",
				sync_with_numbered_registers = true,
			},

			system_clipboard = {
				sync_with_ring = true,
			},
		},

		config = function(_, opts)
			require("yanky").setup(opts)

			-- Browse clipboard / yank history
			vim.keymap.set("n", "<leader>yh", "<cmd>YankyRingHistory<CR>", {
				desc = "Open Yank History",
			})

			-- Cycle through previous yanks
			vim.keymap.set("n", "<C-n>", "<Plug>(YankyCycleForward)")
			vim.keymap.set("n", "<C-p>", "<Plug>(YankyCycleBackward)")

			-- Improved paste mappings
			vim.keymap.set({ "n", "x" }, "p", "<Plug>(YankyPutAfter)")
			vim.keymap.set({ "n", "x" }, "P", "<Plug>(YankyPutBefore)")
		end,
	},
}
