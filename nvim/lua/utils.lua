local M = {}

function M.search(backward)
	vim.cmd('noau normal! "vy"')
	local s = vim.fn.escape(vim.fn.getreg("v"), "\\"):gsub("\n", "\\n"):gsub("\r", "\\r")
	vim.fn.setreg("/", "\\V" .. s)
	vim.api.nvim_feedkeys((backward and "?" or "/") .. "\ngn", "n", false)
end

return M
