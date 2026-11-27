return {
	"sanjay-np/nvim-yt-player",
	dependencies = {
		"nvim-lualine/lualine.nvim", -- Optional, for statusline integration
	},
	config = function()
		require("yt-player").setup({
			-- Optional configuration overrides go here
		})
	end,
}
