local map = vim.keymap.set

local function compareToClip()
	local ftype = vim.api.nvim_eval("&filetype")
	vim.cmd("vsplit")
	vim.cmd("enew")
	vim.cmd("normal! P")
	vim.cmd("setlocal buftype=nowrite")
	vim.cmd("set filetype=" .. ftype)
	vim.cmd("diffthis")
	vim.cmd([[execute "normal! \<C-w>h"]])
	vim.cmd("diffthis")
end

local function goto_diag(next, severity)
	return function()
		vim.diagnostic.jump({
			count = next and 1 or -1,
			severity = severity,
			float = true,
		})
	end
end

-- Better up/down (respect visual lines)
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ "n", "x" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
map({ "n", "x" }, "<Up>", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- Window resize
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase window height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease window height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease window width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase window width" })

-- Move lines
map("n", "<A-j>", "<cmd>m .+1<cr>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>m .-2<cr>==", { desc = "Move line up" })
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move line down" })
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move line up" })
map("v", "<A-j>", ":m '>+1<cr>gv=gv", { desc = "Move selection down" })
map("v", "<A-k>", ":m '<-2<cr>gv=gv", { desc = "Move selection up" })

-- Search
map({ "i", "n" }, "<esc>", "<cmd>noh<cr><esc>", { desc = "Escape and clear hlsearch" })
map(
	"n",
	"<leader>ur",
	"<Cmd>nohlsearch<Bar>diffupdate<Bar>normal! <C-L><CR>",
	{ desc = "Redraw / clear hlsearch / diff update" }
)
map("n", "n", "'Nn'[v:searchforward].'zv'", { expr = true, desc = "Next search result" })
map("x", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next search result" })
map("o", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next search result" })
map("n", "N", "'nN'[v:searchforward].'zv'", { expr = true, desc = "Prev search result" })
map("x", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev search result" })
map("o", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev search result" })

-- Undo break-points
map("i", ",", ",<c-g>u")
map("i", ".", ".<c-g>u")
map("i", ";", ";<c-g>u")

-- Navigate native completion while the popup menu is open.
map("i", "<C-j>", function()
	return vim.fn.pumvisible() == 1 and "<C-n>" or "<C-j>"
end, { expr = true, desc = "Next completion item" })
map("i", "<C-k>", function()
	return vim.fn.pumvisible() == 1 and "<C-p>" or "<C-k>"
end, { expr = true, desc = "Previous completion item" })

-- Save / quit
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w!<cr><esc>", { desc = "Save file" })
map({ "i", "n" }, "<C-q>", "<cmd>silent! xa<cr>", { desc = "Save all and quit" })

-- Indenting
map("v", "<", "<gv")
map("v", ">", ">gv")

-- Windows
map("n", "<leader>wd", "<cmd>q<cr>", { desc = "Delete window", remap = true })
map("n", "<leader>w|", "<cmd>vsplit<cr>", { desc = "Split right", remap = true })
map("n", "<leader>w-", "<cmd>split<cr>", { desc = "Split below", remap = true })

-- Escape shortcuts
map("i", "jj", "<Esc>")
map("i", "kk", "<Esc>")

-- Select all content
map("n", "==", "gg<S-v>G")
map("n", "<A-a>", "ggVG", { noremap = true, silent = true, desc = "Select all" })

-- Commenting (add comment above/below current line)
map("n", "gco", "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Below" })
map("n", "gcO", "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Above" })

-- Create new file
map("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New File" })

-- Copy whole file to clipboard
map("n", "<C-c>", ":%y+<CR>")

-- Better line start/end
map("n", "gl", "$", { desc = "Go to end of line" })
map("n", "gh", "^", { desc = "Go to start of line" })

-- Fold helpers
map("n", "zv", "zMzvzz", { desc = "Close all folds except the current one" })
map("n", "zj", "zcjzOzz", { desc = "Close current fold when open. Always open next fold." })

-- UI helpers
map("n", "<leader>uw", "<cmd>setlocal wrap!<cr>", { desc = "Toggle wrap" })
map("n", "<leader>us", "<cmd>setlocal spell!<cr>", { desc = "Toggle spelling" })
map("n", "<leader>uL", "<cmd>setlocal relativenumber!<cr>", { desc = "Toggle relative line numbers" })
map("n", "<leader>ul", function()
	if vim.wo.number or vim.wo.relativenumber then
		vim.w.line_numbers = { vim.wo.number, vim.wo.relativenumber }
		vim.wo.number, vim.wo.relativenumber = false, false
	else
		local numbers = vim.w.line_numbers or { true, false }
		vim.wo.number, vim.wo.relativenumber = numbers[1], numbers[2]
	end
end, { desc = "Toggle line numbers" })
map("n", "<leader>uc", function()
	if vim.wo.conceallevel > 0 then
		vim.w.previous_conceallevel = vim.wo.conceallevel
		vim.wo.conceallevel = 0
	else
		vim.wo.conceallevel = vim.w.previous_conceallevel or 1
	end
end, { desc = "Toggle conceal" })
map("n", "<leader>ud", function()
	vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, { desc = "Toggle diagnostics" })
map("n", "<leader>uT", function()
	local buf = vim.api.nvim_get_current_buf()
	if vim.treesitter.highlighter.active[buf] then
		vim.treesitter.stop(buf)
	elseif not pcall(vim.treesitter.start, buf) then
		vim.notify("No Tree-sitter parser for this buffer", vim.log.levels.WARN)
	end
end, { desc = "Toggle Tree-sitter highlighting" })
map("n", "<leader>uR", "<cmd>restart<cr>", { desc = "Restart UI" })
map("n", "<leader>ui", vim.show_pos, { desc = "Inspect Pos" })
map("n", "<leader>uI", "<cmd>InspectTree<cr>", { desc = "Inspect Tree" })
map("n", "<leader>nm", "<cmd>message<cr>", { desc = "Message history" })

-- Native logs
map("n", "<leader>ll", "<cmd>log lsp<cr>", { desc = "LSP log" })
map("n", "<leader>ln", "<cmd>log nvim<cr>", { desc = "Neovim log" })
map("n", "<leader>lp", "<cmd>log nvim-pack<cr>", { desc = "Plugin log" })

-- Preserve Smart Splits' Ctrl+L while keeping native multicursor clear and restore.
local multicursors = vim.api.nvim_create_namespace("nvim.multicursor")
map("n", "<leader>mc", function()
	vim.api.nvim_buf_clear_namespace(0, multicursors, 0, -1)
end, { desc = "Clear multicursors" })

-- Esc-to-Insert key remaps
local esc_modes = { "i", "n", "v", "x", "o", "t", "s", "c", "l" }
map(esc_modes, "<Insert>", "<Esc>")

-- Unbind nuisance keys
map(esc_modes, "<F1>", "<Nop>")
map("n", "<C-t>", "<Nop>")

-- Black-hole delete / change
map({ "n", "v" }, "D", '"_d')
map({ "n", "v" }, "C", '"_c')

-- Visual search-and-replace for the current selection
map("x", "<C-r>", '"hy:%s/<C-r>h//g<Left><Left>', { desc = "Substitute visual selection" })

-- Navigation
map("n", "<Backspace>", "^", { desc = "Move to first non-blank character" })
map("n", "]e", goto_diag(true, vim.diagnostic.severity.ERROR), { desc = "Next error" })
map("n", "[e", goto_diag(false, vim.diagnostic.severity.ERROR), { desc = "Prev error" })
map("n", "]w", goto_diag(true, vim.diagnostic.severity.WARN), { desc = "Next warning" })
map("n", "[w", goto_diag(false, vim.diagnostic.severity.WARN), { desc = "Prev warning" })
map("n", "]d", goto_diag(true, { min = vim.diagnostic.severity.WARN }), { desc = "Next diagnostic" })
map("n", "[d", goto_diag(false, { min = vim.diagnostic.severity.WARN }), { desc = "Prev diagnostic" })

-- Diagnostics list (buffer)
map("n", "<leader>xx", function()
	local winid = vim.fn.getloclist(0, { winid = 0 }).winid
	if winid ~= 0 then
		vim.cmd.lclose()
		return
	end
	vim.diagnostic.setloclist({ open = true })
end, { desc = "Buffer diagnostics" })

map("n", "<leader>qq", function()
	if vim.fn.getqflist({ winid = 0 }).winid ~= 0 then
		vim.cmd.cclose()
	else
		vim.cmd.copen()
	end
end, { desc = "Toggle quickfix" })

map("n", "<leader>xv", function()
	local wrapped = vim.diagnostic.config().virtual_lines ~= false
	vim.diagnostic.config({
		virtual_lines = not wrapped and { current_line = true, overflow = "wrap" } or false,
		virtual_text = wrapped,
	})
end, { desc = "Toggle wrapped diagnostics" })

-- Rename (global entry point; LspAttach also adds a buffer-local mapping)
map("n", "<leader>cr", function()
	if #vim.lsp.get_clients({ bufnr = 0 }) == 0 then
		vim.notify("No LSP attached", vim.log.levels.WARN)
		return
	end
	vim.lsp.buf.rename()
end, { desc = "Rename symbol" })

-- Paste without overwriting the yank register
map("v", "p", '"_dP')

-- Diff vs clipboard
map("n", "<leader>D", compareToClip, { desc = "Diff vs clipboard" })
