local mappings = {
	k = "top",
	j = "bottom",
	h = "left",
	l = "right",
}

local function jump(direction)
	local prev = vim.fn.winnr()
	vim.cmd.wincmd(direction)

	if vim.fn.winnr() == prev then
		-- the `--to=$KITTY_LISTEN_ON` env is passed automatically
		vim.fn.system("kitty @ kitten window.py +jump " .. mappings[direction])
	end
end

local function resize(direction)
	local height = direction == "k" or direction == "j"
	local axis = height and 2 or 1
	local cur = vim.fn.winnr()
	local pos = vim.fn.win_screenpos(0)[axis]

	local function edge_at(target)
		local win = vim.fn.winnr(target)
		return win ~= cur and vim.fn.win_screenpos(win)[axis] == pos and target
	end

	-- Move the bottom or right edge when both sides have a neighbor.
	local edge = edge_at(height and "j" or "l") or edge_at(height and "k" or "h")
	if edge then
		vim.cmd.resize { direction == edge and "+10" or "-10", mods = { vertical = not height } }
	else
		vim.fn.system("kitty @ kitten window.py +resize " .. mappings[direction])
	end
end

local function move(direction)
	local prev = vim.fn.winlayout()
	vim.cmd.wincmd(direction:upper())

	if vim.deep_equal(prev, vim.fn.winlayout()) then
		vim.fn.system("kitty @ kitten window.py +move " .. mappings[direction])
	end
end

local function restore_cursor(opts)
	if opts.args == "force" or vim.bo.buftype == "terminal" then
		vim.cmd("startinsert")
		local line, col = unpack(vim.api.nvim_win_get_cursor(0))
		vim.api.nvim_win_set_cursor(0, { line, col + 1 })
	end
end

vim.api.nvim_create_user_command("WindowJumpTop", function() jump("k") end)
vim.api.nvim_create_user_command("WindowJumpBottom", function() jump("j") end)
vim.api.nvim_create_user_command("WindowJumpLeft", function() jump("h") end)
vim.api.nvim_create_user_command("WindowJumpRight", function() jump("l") end)

vim.api.nvim_create_user_command("WindowResizeTop", function() resize("k") end)
vim.api.nvim_create_user_command("WindowResizeBottom", function() resize("j") end)
vim.api.nvim_create_user_command("WindowResizeLeft", function() resize("h") end)
vim.api.nvim_create_user_command("WindowResizeRight", function() resize("l") end)

vim.api.nvim_create_user_command("WindowMoveTop", function() move("k") end)
vim.api.nvim_create_user_command("WindowMoveBottom", function() move("j") end)
vim.api.nvim_create_user_command("WindowMoveLeft", function() move("h") end)
vim.api.nvim_create_user_command("WindowMoveRight", function() move("l") end)

vim.api.nvim_create_user_command("RestoreCursor", restore_cursor, { nargs = "?" })

local function map_set(key, cmd, term)
	vim.keymap.set("", "<C-S-M-w>" .. key, string.format(":%s<CR>:RestoreCursor<CR>", cmd), { silent = true })
	vim.keymap.set("i", "<C-S-M-w>" .. key, string.format("<Esc>:%s<CR>:RestoreCursor<CR>", cmd), { silent = true })

	if term == 1 then
		vim.keymap.set("t", "<C-S-M-w>" .. key, string.format("<C-\\><C-n>:%s<CR>", cmd), { silent = true })
	elseif term == 2 then
		vim.keymap.set("t", "<C-S-M-w>" .. key, string.format("<C-\\><C-n>:%s<CR>:startinsert<CR>", cmd), { silent = true })
	end
end

local function on_close(mode)
	return function()
		local ft = vim.bo.filetype
		if ft == "TelescopePrompt" then
			return "<C-w>w"
		end
		if mode == "c" then
			return "<Esc>"
		end
		if mode == "i" then
			return "<Esc>:q<CR>"
		end
		return ":q<CR>"
	end
end

-- Splitting
vim.opt.splitbelow = true
vim.opt.splitright = true

vim.keymap.set("n", "su", "<cmd>aboveleft split<CR>", { silent = true })
vim.keymap.set("n", "se", "<cmd>belowright split<CR>", { silent = true })
vim.keymap.set("n", "sn", "<cmd>aboveleft vsplit<CR>", { silent = true })
vim.keymap.set("n", "si", "<cmd>belowright vsplit<CR>", { silent = true })

-- Closing
vim.keymap.set("", "<C-S-M-w>c", on_close(""), { expr = true, silent = true })
vim.keymap.set("i", "<C-S-M-w>c", on_close("i"), { expr = true, silent = true })
vim.keymap.set("c", "<C-S-M-w>c", on_close("c"), { expr = true, silent = true })

-- Quitting
vim.keymap.set("", "<C-S-M-w>q", ":qa<CR>", { silent = true })
vim.keymap.set({ "i", "c" }, "<C-S-M-w>q", "<Esc>:qa<CR>", { silent = true })

-- Jumping
map_set("ju", "WindowJumpTop", 1)
map_set("je", "WindowJumpBottom", 1)
map_set("jn", "WindowJumpLeft", 1)
map_set("ji", "WindowJumpRight", 1)

-- Resizing
map_set("ru", "WindowResizeTop", 2)
map_set("re", "WindowResizeBottom", 2)
map_set("rn", "WindowResizeLeft", 2)
map_set("ri", "WindowResizeRight", 2)

-- Moving
map_set("mu", "WindowMoveTop", 2)
map_set("me", "WindowMoveBottom", 2)
map_set("mn", "WindowMoveLeft", 2)
map_set("mi", "WindowMoveRight", 2)
