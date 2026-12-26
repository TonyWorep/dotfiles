return {
	"akinsho/bufferline.nvim",
	version = "*",
	dependencies = { "nvim-tree/nvim-web-devicons", "catppuccin/nvim" },
	opts = function()
		return {
			-- follows catppuccin's transparent_background setting
			highlights = require("catppuccin.special.bufferline").get_theme(),
		}
	end,
}
