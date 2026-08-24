local api = vim.api
local markdown = require("pretty-fold.markdown")
local start_stub

describe("pretty-fold.markdown", function()
	before_each(function()
		start_stub = require("luassert.stub")(vim.treesitter, "start")
	end)

	after_each(function()
		start_stub:revert()
	end)

	it("enables native treesitter folding", function()
		markdown.enable_folding(0)

		assert.stub(start_stub).was_called_with(0, "markdown")
		assert.are.equal("expr", vim.wo.foldmethod)
		assert.are.equal("v:lua.vim.treesitter.foldexpr()", vim.wo.foldexpr)
	end)

	it("does not start a heading fold for a hash comment in a code block", function()
		start_stub:revert()
		api.nvim_buf_set_lines(0, 0, -1, false, {
			"# Document",
			"",
			"```python",
			"# not a heading",
			"print(1)",
			"```",
			"",
			"## Section",
			"body",
		})
		vim.bo.filetype = "markdown"

		local ok = pcall(vim.treesitter.start, 0, "markdown")
		if not ok then
			pending("the Markdown treesitter parser is unavailable")
			return
		end

		markdown.enable_folding(0)
		vim.wait(1000)

		assert.is_not.truthy(vim.treesitter.foldexpr(4):match("^>"))
	end)
end)
