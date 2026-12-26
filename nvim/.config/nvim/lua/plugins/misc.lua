return {
	{
		"christoomey/vim-tmux-navigator",
	},
	{
		"lukas-reineke/indent-blankline.nvim",
		main = "ibl",
		opts = {},
	},
	{
		"windwp/nvim-ts-autotag",
		event = "InsertEnter",
		opts = {
			opts = {
				enable_close = true,
				enable_rename = true,
			},
			per_filetype = {
				["typescriptreact"] = { enable_close = false },
				["javascriptreact"] = { enable_close = false },
			},
		},
	},
	{
		"windwp/nvim-autopairs",
		event = "InsertEnter",
		config = true,
		opts = {},
	},
	{
		"tronikelis/ts-autotag.nvim",
		opts = {
			auto_rename = { enabled = true },
		},
	},
	{
		"brenoprata10/nvim-highlight-colors",
		opts = {},
	},
}
