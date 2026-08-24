---@module 'pretty-fold.markdown'

local M = {}

local foldexpr = "v:lua.vim.treesitter.foldexpr()"

---@param bufnr? integer
---@return nil
function M.enable_folding(bufnr)
	bufnr = bufnr or 0
	local buffer = bufnr == 0 and vim.api.nvim_get_current_buf() or bufnr
	local highlighter = vim.treesitter.highlighter.active[buffer]
	if not highlighter or highlighter.tree:lang() ~= "markdown" then
		vim.treesitter.start(bufnr, "markdown")
	end

	for _, win in ipairs(vim.fn.win_findbuf(buffer)) do
		vim.wo[win].foldmethod = "expr"
		vim.wo[win].foldexpr = foldexpr
	end
end

return M
