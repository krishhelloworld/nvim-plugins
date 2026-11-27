return {
	{
		"ajbucci/ipynb.nvim",

		dependencies = {
			"nvim-treesitter/nvim-treesitter",
			"neovim/nvim-lspconfig",
			"nvim-tree/nvim-web-devicons",
			"folke/snacks.nvim",
		},

		opts = {
			kernel = {
				auto_connect = false,
				show_status = true,
				python_path = nil, -- Detect project .venv automatically
			},

			images = {
				enabled = true,
			},

			inspector = {
				auto_hover = {
					enabled = false,
					delay = 500,
				},
			},

			shadow = {
				location = "temp",
			},
		},
	},
}
