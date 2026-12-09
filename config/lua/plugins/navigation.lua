-- Navigation: smart-splits, yazi.nvim
local map = vim.keymap.set

-- ── smart-splits ──────────────────────────────────────────────────────
require("smart-splits").setup({})
map("n", "<C-h>", require("smart-splits").move_cursor_left)
map("n", "<C-j>", require("smart-splits").move_cursor_down)
map("n", "<C-k>", require("smart-splits").move_cursor_up)
map("n", "<C-l>", require("smart-splits").move_cursor_right)
map("n", "<C-S-h>", require("smart-splits").resize_left)
map("n", "<C-S-j>", require("smart-splits").resize_down)
map("n", "<C-S-k>", require("smart-splits").resize_up)
map("n", "<C-S-l>", require("smart-splits").resize_right)

-- ── yazi ──────────────────────────────────────────────────────────────
-- Let Yazi handle local directories and keep netrw available for remote paths.
vim.g.loaded_nvim_dir_plugin = true
vim.cmd.packadd("netrw") -- Yazi clears netrw's local directory autocmds during setup.
require("yazi").setup({
	open_for_directories = true,
	floating_window_scaling_factor = 0.80,
})

map("n", "<leader>e", function()
	require("yazi").yazi()
end, { desc = "Yazi" })
map("n", "<leader>E", function()
	require("yazi").yazi(nil, vim.fn.getcwd())
end, { desc = "Yazi cwd" })

map("n", "<leader>gg", function()
	local cwd = vim.fn.getcwd()
	vim.cmd.tabnew()
	local buf = vim.api.nvim_get_current_buf()
	vim.bo[buf].bufhidden = "wipe"
	vim.fn.jobstart({ "lazygit" }, {
		cwd = cwd,
		term = true,
		on_exit = function(_, status)
			if status == 0 and vim.api.nvim_buf_is_valid(buf) then
				vim.api.nvim_buf_delete(buf, { force = true })
			end
		end,
	})
	vim.cmd.startinsert()
end, { desc = "Lazygit" })
