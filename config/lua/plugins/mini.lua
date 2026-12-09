-- mini.nvim modules

-- Icons: used by mini.pick/tabline/etc.
require("mini.icons").setup()

local starter = require("mini.starter")
starter.setup({
	header = function()
		return vim.fn.fnamemodify(vim.fn.getcwd(), ":~")
	end,
	items = {
		{ name = "Find files", action = "Pick files", section = "Find" },
		{ name = "Search text", action = "Pick grep_live", section = "Find" },
		starter.sections.recent_files(5, false, false),
		starter.sections.builtin_actions(),
	},
	footer = "j/k move  ·  Enter open",
})
vim.api.nvim_create_autocmd("User", {
	group = vim.api.nvim_create_augroup("nvim_min_starter", { clear = true }),
	pattern = "MiniStarterOpened",
	callback = function()
		vim.keymap.set("n", "j", function()
			starter.update_current_item("next")
		end, { buffer = true, desc = "Next Starter item" })
		vim.keymap.set("n", "k", function()
			starter.update_current_item("prev")
		end, { buffer = true, desc = "Previous Starter item" })
	end,
})

-- ── mini.pairs ────────────────────────────────────────────────────────
require("mini.pairs").setup({
	modes = { insert = true, command = false, terminal = false },
})

-- ── mini.surround ─────────────────────────────────────────────────────
require("mini.surround").setup({
	mappings = {
		add = "gsa",
		delete = "gsd",
		find = "gsf",
		find_left = "gsF",
		highlight = "gsh",
		replace = "gsr",
		update_n_lines = "gsn",
	},
})

-- ── mini.jump2d (flash replacement) ───────────────────────────────────
local jump2d = require("mini.jump2d")
jump2d.setup({
	labels = "asdfghjklqwertyuiopzxcvbnm",
	view = { dim = true, n_steps_ahead = 1 },
	mappings = { start_jumping = "" },
})

vim.keymap.set("n", "s", function()
	jump2d.start()
end, { desc = "Jump" })
vim.keymap.set("n", "S", function()
	jump2d.start(jump2d.builtin_opts.word_start)
end, { desc = "Jump (word start)" })
vim.keymap.set("n", "<leader>jl", function()
	jump2d.start(jump2d.builtin_opts.line_start)
end, { desc = "Jump (line start)" })
vim.keymap.set("n", "<leader>jc", function()
	jump2d.start(jump2d.builtin_opts.single_character)
end, { desc = "Jump (typed character)" })

-- ── mini.cursorword (illuminate replacement) ──────────────────────────
require("mini.cursorword").setup()

-- ── mini.bufremove (buffer delete without wrecking windows) ────────────
require("mini.bufremove").setup()

-- ── mini.hipatterns (color + TODO highlights) ─────────────────────────
local hipatterns = require("mini.hipatterns")
hipatterns.setup({
	highlighters = {
		hex_color = hipatterns.gen_highlighter.hex_color(),
		todo_TODO = { pattern = "%f[%w]TODO%f[%W]", group = "Todo" },
		todo_FIXME = { pattern = "%f[%w]FIXME%f[%W]", group = "Todo" },
		todo_HACK = { pattern = "%f[%w]HACK%f[%W]", group = "Todo" },
		todo_WARN = { pattern = "%f[%w]WARN%f[%W]", group = "Todo" },
		todo_NOTE = { pattern = "%f[%w]NOTE%f[%W]", group = "Todo" },
		todo_BUG = { pattern = "%f[%w]BUG%f[%W]", group = "Todo" },
	},
})

-- ── mini.diff (gitsigns replacement) ──────────────────────────────────
require("mini.diff").setup({
	mappings = {
		goto_prev = "[h",
		goto_next = "]h",
	},
})

-- ── mini.tabline (bufferline replacement) ─────────────────────────────
-- Minimal pin support is implemented via keymaps in `plugins/ui.lua`.
require("mini.tabline").setup({
	format = function(buf_id, label)
		local pins = vim.g.pinned_buffers
		local is_pinned = type(pins) == "table" and (pins[tostring(buf_id)] or pins[buf_id])
		if is_pinned then
			label = "󰐃 " .. label
		end
		return MiniTabline.default_format(buf_id, label)
	end,
})

-- ── mini.clue (which-key replacement) ─────────────────────────────────
local miniclue = require("mini.clue")
miniclue.setup({
	window = {
		delay = 0,
	},
	triggers = {
		{ mode = "n", keys = "<Leader>" },
		{ mode = "x", keys = "<Leader>" },
		{ mode = "n", keys = "g" },
		{ mode = "x", keys = "g" },
		{ mode = "n", keys = "z" },
		{ mode = "n", keys = "[" },
		{ mode = "n", keys = "]" },
		{ mode = "x", keys = "[" },
		{ mode = "x", keys = "]" },
		{ mode = "i", keys = "<C-x>" },
		{ mode = "n", keys = "<C-w>" },
	},
	clues = {
		miniclue.gen_clues.builtin_completion(),
		miniclue.gen_clues.g(),
		miniclue.gen_clues.marks(),
		miniclue.gen_clues.registers(),
		miniclue.gen_clues.windows(),
		miniclue.gen_clues.z(),

		{ mode = "n", keys = "<leader>b", desc = "+buffers" },
		{ mode = "n", keys = "<leader>c", desc = "+code" },
		{ mode = "n", keys = "<leader>e", desc = "Yazi" },
		{ mode = "n", keys = "<leader>E", desc = "Yazi cwd" },
		{ mode = "n", keys = "<leader>f", desc = "+find" },
		{ mode = "n", keys = "<leader>g", desc = "+git" },
		{ mode = "n", keys = "<leader>j", desc = "+jump" },
		{ mode = "n", keys = "<leader>l", desc = "+lsp" },
		{ mode = "n", keys = "<leader>p", desc = "+yanky" },
		{ mode = "n", keys = "<leader>q", desc = "+quickfix/session" },
		{ mode = "n", keys = "<leader>s", desc = "+search" },
		{ mode = "n", keys = "<leader>u", desc = "+ui" },
		{ mode = "n", keys = "<leader>w", desc = "+window" },
		{ mode = "n", keys = "<leader>x", desc = "+diagnostics" },
	},
})

-- ── mini.pick + mini.extra ────────────────────────────────────────────
local mini_pick = require("mini.pick")
local min_side_preview_columns = 68
mini_pick.setup({
	mappings = {
		move_down = "<C-j>",
		move_up = "<C-k>",
	},
	window = {
		config = function()
			local height = math.floor(0.618 * vim.o.lines)
			local side_preview = vim.o.columns >= min_side_preview_columns
			local width = math.floor((side_preview and 0.46 or 0.86) * vim.o.columns)
			local gap = 2
			local total = side_preview and (2 * width) + gap or width
			return {
				relative = "editor",
				anchor = "NW",
				height = height,
				width = width,
				row = math.floor(0.5 * (vim.o.lines - height)),
				col = math.floor(0.5 * (vim.o.columns - total)),
				border = "rounded",
			}
		end,
	},
})

require("mini.extra").setup() -- registers extra pickers into :Pick

local function match_files(paths, inds, query)
	if #query == 0 then
		return mini_pick.default_match(paths, inds, query)
	end

	-- Filter on full paths, then rank the matches that also match by filename first.
	coroutine.wrap(function()
		local querytick = mini_pick.get_querytick()
		local match_opts = { sync = true }
		local path_matches = mini_pick.default_match(paths, inds, query, match_opts)
		if not path_matches then
			return
		end

		local names, name_inds = {}, {}
		for index, path_ind in ipairs(path_matches) do
			names[index] = vim.fs.basename(paths[path_ind])
			name_inds[index] = index
		end
		local name_matches = mini_pick.default_match(names, name_inds, query, match_opts)
		if not name_matches or mini_pick.get_querytick() ~= querytick then
			return
		end

		local ranked, matched_by_name = {}, {}
		for _, name_ind in ipairs(name_matches) do
			local path_ind = path_matches[name_ind]
			ranked[#ranked + 1] = path_ind
			matched_by_name[path_ind] = true
		end
		for _, path_ind in ipairs(path_matches) do
			if not matched_by_name[path_ind] then
				ranked[#ranked + 1] = path_ind
			end
		end
		mini_pick.set_picker_match_inds(ranked)
	end)()
end

local function pick_files(local_opts)
	return mini_pick.builtin.files(local_opts, {
		source = { cwd = local_opts and local_opts.cwd, match = match_files },
	})
end
mini_pick.registry.files = pick_files

-- Refresh the preview when MiniPick renders matches, including async grep results.
vim.api.nvim_create_autocmd("User", {
	group = vim.api.nvim_create_augroup("nvim_min_pick_preview", { clear = true }),
	pattern = "MiniPickStart",
	callback = function()
		local state = mini_pick.get_picker_state()
		if not state or vim.o.columns < min_side_preview_columns then
			return
		end

		local main_win, main_buf = state.windows.main, state.buffers.main
		local config = vim.api.nvim_win_get_config(main_win)
		local preview = mini_pick.get_picker_opts().source.preview

		local function new_preview_buffer()
			local buf = vim.api.nvim_create_buf(false, true)
			vim.bo[buf].bufhidden = "wipe"
			return buf
		end

		local preview_win = vim.api.nvim_open_win(new_preview_buffer(), false, {
			relative = "win",
			win = main_win,
			row = -1,
			col = config.width + 1,
			width = config.width,
			height = config.height,
			border = "rounded",
			style = "minimal",
			focusable = false,
			zindex = config.zindex,
		})
		vim.wo[preview_win].winhighlight = "NormalFloat:MiniPickNormal,FloatBorder:MiniPickBorder"

		local last_item, pending
		local function schedule_preview()
			if pending then
				return
			end
			pending = true
			vim.schedule(function()
				pending = false
				if not vim.api.nvim_win_is_valid(preview_win) then
					return
				end
				local matches = mini_pick.get_picker_matches()
				local item = matches and matches.current
				if rawequal(item, last_item) then
					return
				end
				last_item = item

				local buf = new_preview_buffer()
				vim.api.nvim_win_set_buf(preview_win, buf)
				if item ~= nil then
					-- Relative file and grep paths are resolved in the picker's cwd.
					vim.api.nvim_win_call(main_win, function()
						preview(buf, item)
					end)
				end
			end)
		end

		vim.api.nvim_buf_attach(main_buf, false, { on_lines = schedule_preview })
		vim.api.nvim_create_autocmd("User", {
			pattern = "MiniPickStop",
			once = true,
			callback = function()
				if vim.api.nvim_win_is_valid(preview_win) then
					vim.api.nvim_win_close(preview_win, true)
				end
			end,
		})
		schedule_preview()
	end,
})

-- ── mini.pick: keymaps + custom pickers ───────────────────────────────
do
	local map = vim.keymap.set
	local pick = require("mini.pick").builtin
	local extra = require("mini.extra").pickers

	local function pick_buffers_pinned()
		local buffers_output = vim.api.nvim_exec("buffers", true)
		local pins = type(vim.g.pinned_buffers) == "table" and vim.g.pinned_buffers or {}

		local items = {}
		for _, l in ipairs(vim.split(buffers_output, "\n")) do
			local buf_str, name = l:match("^%s*%d+"), l:match('"(.*)"')
			local buf_id = tonumber(buf_str)
			if buf_id ~= nil then
				local pin = (pins[tostring(buf_id)] or pins[buf_id]) and "󰐃 " or "  "
				table.insert(items, { text = pin .. (name or ""), path = name, bufnr = buf_id })
			end
		end

		local MiniPick = require("mini.pick")
		MiniPick.start({
			source = {
				name = "Buffers",
				items = items,
				show = function(buf_id, its, query)
					MiniPick.default_show(buf_id, its, query, { show_icons = true })
				end,
			},
		})
	end

	local function visual_selection()
		local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
		return table.concat(lines, "\n")
	end

	local todo_pattern = "\\b(TODO|FIXME|HACK|WARN|NOTE|BUG)\\b"
	local function pick_todos()
		pick.grep({ pattern = todo_pattern })
	end

	local function pick_word()
		pick.grep({ pattern = vim.fn.expand("<cword>"), method = "plain" })
	end

	-- files / buffers
	map("n", "<leader><leader>", pick_files, { desc = "Find Files" })
	map("n", "<leader><space>", pick_files, { desc = "Find Files" })
	map("n", "<leader>f", pick_files, { desc = "Find Files" })
	map("n", "<leader>ff", pick_files, { desc = "Find Files" })
	map("n", "<leader>fc", function()
		pick_files({ cwd = vim.fn.stdpath("config") })
	end, { desc = "Find Config File" })
	map("n", "<leader>'", pick_buffers_pinned, { desc = "Buffers" })
	map("n", "<leader>fb", pick_buffers_pinned, { desc = "Buffers" })
	map("n", "<leader>bc", pick_buffers_pinned, { desc = "Pick buffer" })
	map("n", "<leader>fr", function()
		extra.oldfiles()
	end, { desc = "Recent" })
	map("n", "<leader>fg", function()
		extra.git_files()
	end, { desc = "Find Git Files" })

	-- extra `<leader>f*` aliases (old ~/nvim-min set); `fg` is taken by git files above
	map("n", "<leader>fG", function()
		pick.grep_live({ cwd = vim.uv.cwd() })
	end, { desc = "Grep live" })
	map("n", "<leader>fd", function()
		extra.diagnostic({ scope = "all" })
	end, { desc = "Find diagnostics" })
	map("n", "<leader>fo", function()
		extra.oldfiles()
	end, { desc = "Find old files" })
	map("n", "<leader>fh", function()
		extra.git_hunks()
	end, { desc = "Find git hunks" })
	map("n", "<leader>ft", pick_todos, { desc = "Find TODO/FIXME" })

	-- grep / search
	map("n", "<leader>/", function()
		pick.grep_live({ cwd = vim.uv.cwd() })
	end, { desc = "Grep live" })
	map("v", "<leader>/", function()
		pick.grep({ pattern = visual_selection(), cwd = vim.uv.cwd() })
	end, { desc = "Grep selection" })
	map("n", "<leader>sg", function()
		pick.grep({ cwd = vim.uv.cwd() })
	end, { desc = "Grep" })
	map({ "n", "x" }, "<leader>sw", pick_word, { desc = "Word/Selection" })
	map("n", "<leader>s/", function()
		extra.history({ scope = "/" })
	end, { desc = "Search History" })
	map("n", "<leader>:", function()
		extra.history({ scope = ":" })
	end, { desc = "Command History" })
	map("n", "<leader>sc", function()
		extra.history({ scope = ":" })
	end, { desc = "Command History" })

	-- misc pickers
	map("n", '<leader>s"', extra.registers, { desc = "Registers" })
	map("n", "<leader>sC", extra.commands, { desc = "Commands" })
	map("n", "<leader>sH", extra.hl_groups, { desc = "Highlights" })
	map("n", "<leader>sM", extra.manpages, { desc = "Man pages" })
	map("n", "<leader>uC", extra.colorschemes, { desc = "Colorschemes" })
	map("n", "<leader>sl", function()
		extra.list({ scope = "location" })
	end, { desc = "Location list" })
	map("n", "<leader>sb", function()
		extra.buf_lines({ scope = "all" })
	end, { desc = "Buffer Lines" })
	map("n", "<leader>sd", function()
		extra.diagnostic({ scope = "all" })
	end, { desc = "Diagnostics" })
	map("n", "<leader>sh", function()
		pick.help()
	end, { desc = "Help Pages" })
	map("n", "<leader>sk", function()
		extra.keymaps()
	end, { desc = "Keymaps" })
	map("n", "<leader>sm", function()
		extra.marks()
	end, { desc = "Marks" })
	map("n", "<leader>sq", function()
		extra.list({ scope = "quickfix" })
	end, { desc = "Quickfix List" })
	map("n", "<leader>sR", function()
		pick.resume()
	end, { desc = "Resume" })
	map("n", "<leader>st", pick_todos, { desc = "Todo" })

	-- LSP pickers
	map("n", "<leader>ss", function()
		extra.lsp({ scope = "document_symbol" })
	end, { desc = "LSP Symbols" })
	map("n", "<leader>sS", function()
		extra.lsp({ scope = "workspace_symbol" })
	end, { desc = "LSP Workspace Symbols" })
	map("n", "gd", function()
		extra.lsp({ scope = "definition" })
	end, { desc = "Goto Definition" })
	map("n", "gD", function()
		extra.lsp({ scope = "declaration" })
	end, { desc = "Goto Declaration" })
	map("n", "gr", function()
		extra.lsp({ scope = "references" })
	end, { desc = "References", nowait = true })
	map("n", "gI", function()
		extra.lsp({ scope = "implementation" })
	end, { desc = "Goto Implementation" })
	map("n", "gy", function()
		extra.lsp({ scope = "type_definition" })
	end, { desc = "Goto Type Definition" })

	-- expose as `:Pick in_todo`
	_G.MiniPick.registry.in_todo = pick_todos
end
