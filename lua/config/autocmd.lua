local group = vim.api.nvim_create_augroup("user", { clear = true })

-- Highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
	group = group,
	callback = function()
		vim.hl.hl_op()
	end,
})

-- Restore last cursor position
vim.api.nvim_create_autocmd("BufReadPost", {
	group = group,
	callback = function(event)
		local exclude = {
			"gitcommit",
			"gitrebase",
		}
		local buf = event.buf
		if vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.b[buf].user_last_loc then
			return
		end
		vim.b[buf].user_last_loc = true
		local mark = vim.api.nvim_buf_get_mark(buf, '"')
		local lines = vim.api.nvim_buf_line_count(buf)
		if mark[1] > 0 and mark[1] <= lines then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
})

-- Reload files changed outside of Neovim (needed with 'autoread')
vim.api.nvim_create_autocmd({
	"FocusGained",
	"TermLeave",
	"BufEnter",
}, {
	group = group,
	callback = function()
		if vim.o.buftype == "" and vim.fn.getcmdwintype() == "" then
			vim.cmd("checktime")
		end
	end,
})

-- Keep splits equal after resizing the terminal window
vim.api.nvim_create_autocmd("VimResized", {
	group = group,
	callback = function()
		local tab = vim.fn.tabpagenr()
		vim.cmd("tabdo wincmd =")
		vim.cmd("tabnext " .. tab)
	end,
})

-- Create missing parent directories on save
vim.api.nvim_create_autocmd("BufWritePre", {
	group = group,
	callback = function(event)
		if event.match:match("^%w%w+:[\\/][\\/]") then
			return
		end
		local file = vim.uv.fs_realpath(event.match) or event.match
		vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
	end,
})

-- Close auxiliary windows with 'q'
vim.api.nvim_create_autocmd("FileType", {
	group = group,
	pattern = {
		"help",
		"qf",
		"man",
		"checkhealth",
		"lspinfo",
		"notify",
		"startuptime",
		"dap-float",
	},
	callback = function(event)
		vim.bo[event.buf].buflisted = false
		vim.keymap.set("n", "q", "<cmd>close<CR>", {
			buffer = event.buf,
			silent = true,
			desc = "close window",
		})
	end,
})

-- Prose: spell checking (wrap is already global)
vim.api.nvim_create_autocmd("FileType", {
	group = group,
	pattern = {
		"markdown",
		"gitcommit",
		"text",
	},
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.spell = true
	end,
})

-- Terminal: enter insert mode right away
vim.api.nvim_create_autocmd("TermOpen", {
	group = group,
	callback = function()
		vim.cmd("startinsert")
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	group = group,
	pattern = "java",
	callback = function()
		require("jdtls.jdtls_setup").setup()
	end,
})

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		if vim.bo[args.buf].filetype == "eruby" then
			vim.lsp.inlay_hint.enable(false, { bufnr = args.buf })
		end
	end,
})

vim.api.nvim_create_autocmd("VimEnter", {
	group = vim.api.nvim_create_augroup("user_startup", { clear = true }),
	nested = true, -- para que el README dispare filetype, treesitter, etc.
	callback = function()
		if vim.fn.argc() ~= 1 then
			return
		end
		local dir = vim.fn.fnamemodify(vim.fn.argv(0), ":p")
		if vim.fn.isdirectory(dir) == 0 then
			return
		end
		vim.cmd.cd(vim.fn.fnameescape(dir))
		local dir_buf = vim.api.nvim_get_current_buf()
		local readme
		for name, type in vim.fs.dir(dir) do
			if name:lower() == "readme.md" and type ~= "directory" then
				readme = vim.fs.joinpath(dir, name)
				break
			end
		end
		if readme then
			vim.cmd.edit(vim.fn.fnameescape(readme))
		else
			require("alpha").start(false)
		end
		if vim.api.nvim_get_current_buf() ~= dir_buf and vim.api.nvim_buf_is_valid(dir_buf) then
			vim.api.nvim_buf_delete(dir_buf, {})
		end
	end,
})

vim.api.nvim_create_user_command("Format", function(args)
	local range = nil
	if args.count ~= -1 then
		local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
		range = {
			start = { args.line1, 0 },
			["end"] = { args.line2, end_line:len() },
		}
	end
	require("conform").format({ async = true, lsp_format = "fallback", range = range })
end, { range = true })
