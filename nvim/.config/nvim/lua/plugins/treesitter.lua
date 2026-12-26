return {
	"nvim-treesitter/nvim-treesitter",
	lazy = false,
	build = ":TSUpdate",

	config = function()
		local ts = require("nvim-treesitter")
		ts.setup({
			install_dir = vim.fn.stdpath("data") .. "/site",
		})

		ts.install({
			"lua",
			"python",
			"typescript",
			"javascript",
			"java",
			"tsx",
			"markdown",
			"markdown_inline",
			"svelte",
			"html",
			"css",
			"scss",
			"pug",
			"c",
		})

		vim.api.nvim_create_autocmd("FileType", {
			callback = function()
				local ok = pcall(vim.treesitter.start)
				if not ok then
					return
				end
			end,
		})
	end,
}
