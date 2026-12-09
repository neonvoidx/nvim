local function augroup(name)
	return vim.api.nvim_create_augroup("autocmd_" .. name, { clear = true })
end

vim.treesitter.language.register("bash", "sh")
vim.treesitter.language.register("javascript", "javascriptreact")
vim.treesitter.language.register("tsx", "typescriptreact")

vim.api.nvim_create_autocmd("FileType", {
	group = augroup("treesitter_highlight"),
	desc = "Enable Tree-sitter highlighting when a parser and highlight query are available",
	callback = function(event)
		local lang = vim.treesitter.language.get_lang(event.match)
		if lang then
			-- Compiling the highlight query also checks that its parser can load.
			local ok, query = pcall(vim.treesitter.query.get, lang, "highlights")
			if ok and query and pcall(vim.treesitter.start, event.buf, lang) then
				return
			end
		end
		-- Restore regular syntax if this buffer previously had Tree-sitter highlighting.
		vim.treesitter.stop(event.buf)
	end,
})

local function update_folds(bufnr, detaching)
	if vim.bo[bufnr].buftype ~= "" then
		return
	end

	local clients = vim.lsp.get_clients({ bufnr = bufnr, method = "textDocument/foldingRange" })
	local use_lsp = vim.iter(clients):any(function(client)
		return client.id ~= detaching
	end)

	local method, expr, foldtext = "expr", "v:lua.vim.lsp.foldexpr()", "v:lua.vim.lsp.foldtext()"
	if not use_lsp then
		local lang = vim.treesitter.language.get_lang(vim.bo[bufnr].filetype)
		local ok, query = pcall(vim.treesitter.query.get, lang, "folds")
		method = ok and query and "expr" or "indent"
		expr, foldtext = "v:lua.vim.treesitter.foldexpr()", ""
	end

	for _, win in ipairs(vim.fn.win_findbuf(bufnr)) do
		if not vim.wo[win].diff then
			local opts = vim.wo[win][0]
			if opts.foldexpr ~= expr then
				opts.foldexpr = expr
			end
			if opts.foldmethod ~= method then
				opts.foldmethod = method
			end
			opts.foldtext = foldtext
		end
	end
end

local folds_group = augroup("native_folds")
vim.api.nvim_create_autocmd({ "BufWinEnter", "FileType", "LspAttach", "LspDetach" }, {
	group = folds_group,
	desc = "Use LSP, Tree-sitter, or indentation for folds",
	callback = function(event)
		-- LspDetach runs before the client is removed from the buffer.
		local detaching = event.event == "LspDetach" and event.data.client_id
		update_folds(event.buf, detaching)
	end,
})

vim.api.nvim_create_autocmd("OptionSet", {
	group = folds_group,
	pattern = "diff",
	desc = "Refresh native folds after leaving diff mode",
	callback = function()
		if not vim.wo.diff then
			local bufnr = vim.api.nvim_get_current_buf()
			-- :diffoff restores the saved fold method after changing 'diff'.
			vim.schedule(function()
				if vim.api.nvim_buf_is_loaded(bufnr) then
					update_folds(bufnr)
				end
			end)
		end
	end,
})

-- Equalize splits after window resize
vim.api.nvim_create_autocmd({ "VimResized" }, {
	group = augroup("resize_splits"),
	callback = function()
		local current_tab = vim.fn.tabpagenr()
		vim.cmd("tabdo wincmd =")
		vim.cmd("tabnext " .. current_tab)
	end,
})

-- Jump to last cursor position when reopening a buffer
vim.api.nvim_create_autocmd("BufReadPost", {
	group = augroup("last_loc"),
	callback = function(event)
		local exclude = { "gitcommit" }
		local buf = event.buf
		if vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.b[buf].autocmd_last_loc then
			return
		end
		vim.b[buf].autocmd_last_loc = true
		local mark = vim.api.nvim_buf_get_mark(buf, '"')
		local lcount = vim.api.nvim_buf_line_count(buf)
		if mark[1] > 0 and mark[1] <= lcount then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
})

-- Close auxiliary filetypes with <q>
vim.api.nvim_create_autocmd("FileType", {
	group = augroup("close_with_q"),
	pattern = {
		"help",
		"lspinfo",
		"man",
		"notify",
		"qf",
		"query",
		"startuptime",
		"tsplayground",
		"checkhealth",
	},
	callback = function(event)
		vim.bo[event.buf].buflisted = false
		vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = event.buf, silent = true })
	end,
})

-- Shell syntax for environment files
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
	group = augroup("env_filetype"),
	pattern = { "*.env", ".env.*" },
	callback = function()
		vim.opt_local.filetype = "sh"
	end,
})

-- Enable line wrap for prose filetypes
vim.api.nvim_create_autocmd("FileType", {
	group = augroup("wrap_ft"),
	pattern = { "gitcommit", "markdown" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
	end,
})

-- Enable spell checking for prose filetypes
vim.api.nvim_create_autocmd("FileType", {
	group = augroup("spell_ft"),
	pattern = { "gitcommit", "markdown" },
	callback = function()
		vim.opt_local.spell = true
	end,
})

-- Auto-create missing parent directories on save
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
	group = augroup("auto_create_dir"),
	callback = function(event)
		if event.match:match("^%w%w+://") then
			return
		end
		local file = vim.uv.fs_realpath(event.match) or event.match
		vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
	end,
})

-- Hide relative line numbers in insert mode, then restore the window setting.
local numtog = augroup("NumberToggle")
vim.api.nvim_create_autocmd({ "InsertEnter" }, {
	group = numtog,
	pattern = "*",
	callback = function()
		if vim.bo.filetype == "oil" then
			return
		end
		vim.w.relativenumber_before_insert = vim.wo.relativenumber
		vim.wo.relativenumber = false
	end,
})
vim.api.nvim_create_autocmd({ "InsertLeave" }, {
	group = numtog,
	pattern = "*",
	callback = function()
		local previous = vim.w.relativenumber_before_insert
		if previous ~= nil then
			vim.wo.relativenumber = previous
			vim.w.relativenumber_before_insert = nil
		end
	end,
})

-- Briefly highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
	group = augroup("highlight_yank"),
	desc = "Highlight when yanking (copying) text",
	callback = function()
		-- 0.13+: use `vim.hl.hl_op` (avoids deprecated `vim.hl.on_yank`).
		pcall(vim.hl.hl_op, { higroup = "IncSearch", timeout = 150 })
	end,
})
