vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.smartindent = true

vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.clipboard = "unnamedplus"
vim.opt.wrap = false
vim.opt.linebreak = true

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

vim.opt.termguicolors = true
vim.g.have_nerd_font = true

-- LSP
vim.diagnostic.config({
	virtual_text = true,
})

vim.filetype.add({
	extension = {
		puml = "plantuml",
		plantuml = "plantuml",
	},
})

local plantuml_jobs = {}

vim.api.nvim_create_autocmd("BufWritePost", {
	pattern = "*.puml",
	callback = function()
		local file = vim.fn.expand("%:p")
		local dir = vim.fn.expand("%:p:h")
		local basename = vim.fn.expand("%:t:r")
		local out = dir .. "/" .. basename .. ".png"

		-- render into a hidden tmp dir alongside the file, so the
		-- final rename() is guaranteed to be on the same filesystem
		-- (and therefore atomic)
		local tmp_dir = dir .. "/.plantuml_tmp"
		vim.fn.mkdir(tmp_dir, "p")
		local tmp_out = tmp_dir .. "/" .. basename .. ".png"

		vim.notify("Rendering PlantUML...", vim.log.levels.INFO)
		vim.fn.jobstart({ "plantuml", "-tpng", "-o", tmp_dir, file }, {
			on_exit = function(_, code)
				vim.schedule(function()
					if code ~= 0 then
						vim.notify("PlantUML render failed, code " .. code, vim.log.levels.ERROR)
						return
					end

					-- atomic swap into place
					local ok = vim.fn.rename(tmp_out, out) == 0
					if not ok then
						vim.notify("Failed to move rendered PNG into place", vim.log.levels.ERROR)
						return
					end

					vim.notify("Render OK", vim.log.levels.INFO)

					local job = plantuml_jobs[out]
					local still_running = job and vim.fn.jobwait({ job }, 0)[1] == -1

					if still_running then
						return -- imv will pick up the atomic rename cleanly
					end

					plantuml_jobs[out] = vim.fn.jobstart({ "imv", out }, { detach = true })
				end)
			end,
		})
	end,
})
