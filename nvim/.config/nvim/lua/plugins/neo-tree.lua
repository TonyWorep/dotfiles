return {
	{
		"nvim-neo-tree/neo-tree.nvim",
		branch = "v3.x",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"MunifTanjim/nui.nvim",
			"nvim-tree/nvim-web-devicons",
		},
		opts = {
			filesystem = {
				bind_to_cwd = false,
				follow_current_file = {
					enabled = true,
				},
				filtered_items = {
					visible = true,
				},
			},
		},
	},
}
