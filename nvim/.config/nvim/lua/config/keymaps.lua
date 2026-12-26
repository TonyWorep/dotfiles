-- Standard
vim.keymap.set("i", "kj", "<Esc>", { noremap = true })
vim.keymap.set("n", "<C-S>", function()
	vim.lsp.buf.format() -- None LS
	vim.cmd("write")
end, {})

-- Telescope
local builtin = require("telescope.builtin")
vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Telescope find files" })
vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Telescope live grep" })
vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Telescope buffers" })
vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Telescope help tags" })

-- Neo tree
vim.keymap.set("n", "<C-e>", ":Neotree focus left <cr>")

-- LSP
vim.keymap.set("n", "K", vim.lsp.buf.hover, {})
vim.keymap.set("n", "gD", vim.lsp.buf.declaration, {})
vim.keymap.set("n", "<leader><leader>", vim.lsp.buf.definition, {})
vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, {})
vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float)

-- BufferLine
vim.keymap.set("n", "<leader>bd", ":BufferLineCloseOthers <cr>")

-- Vim Test
vim.keymap.set("n", "<leader>t", ":TestNearest <cr>")
vim.keymap.set("n", "<leader>T", ":TestFile <cr>")
vim.keymap.set("n", "<leader>a", ":TestSuite <cr>")

-- Render markdown
vim.keymap.set("n", "<bs>", ":edit #<cr>", { silent = true })
