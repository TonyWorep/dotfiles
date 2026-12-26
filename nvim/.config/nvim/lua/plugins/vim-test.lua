return {
	"vim-test/vim-test",
	dependencies = {
		"preservim/vimux",
	},
	init = function()
		vim.g["test#strategy"] = "vimux"
		vim.g["VimuxOrientation"] = "h"
		vim.g["VimuxHeight"] = "100"
	end,
}
