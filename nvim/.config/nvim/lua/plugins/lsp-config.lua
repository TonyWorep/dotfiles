local servers = {
	"lua_ls",
	"vtsls",
	"pyright",
	"jdtls",
	"marksman",
	"tailwindcss",
	"svelte",
	"clangd",
}

return {
	{
		"williamboman/mason.nvim",
		opts = {},
	},
	{
		"williamboman/mason-lspconfig.nvim",
		dependencies = { "williamboman/mason.nvim" },
		opts = {
			ensure_installed = servers,
			automatic_enable = true,
		},
	},
	{
		"neovim/nvim-lspconfig",
		config = function()
			local capabilities = require("blink.cmp").get_lsp_capabilities()

			vim.lsp.config("*", {
				capabilities = capabilities,
			})

			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						runtime = { version = "LuaJIT" },
						diagnostics = { globals = { "vim" } },
						workspace = {
							checkThirdParty = false,
							library = vim.api.nvim_get_runtime_file("", true),
						},
						telemetry = { enable = false },
					},
				},
			})

			vim.lsp.config("jdtls", {
				cmd_env = {
					JAVA_HOME = "/usr/lib/jvm/java-27-openjdk",
				},
				settings = {
					java = {
						configuration = {
							runtimes = {
								{
									name = "JavaSE-21",
									path = "/usr/lib/jvm/java-21-openjdk",
									default = true,
								},
							},
						},
					},
				},
			})
		end,
	},
}
