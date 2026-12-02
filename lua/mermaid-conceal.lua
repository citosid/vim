local M = {}

M.ns = vim.api.nvim_create_namespace("mermaid-conceal")

local query

---Conceal the body and closing fence of mermaid blocks the cursor is not in.
---The info line stays visible because diagram.nvim anchors the image to it.
---@param bufnr integer
function M.update(bufnr)
	vim.api.nvim_buf_clear_namespace(bufnr, M.ns, 0, -1)

	local ok, parser = pcall(vim.treesitter.get_parser, bufnr, "markdown")
	if not ok or not parser then
		return
	end
	query = query or vim.treesitter.query.parse("markdown", "(fenced_code_block (info_string) @info) @block")

	local root = parser:parse()[1]:root()
	local cursor_row = vim.api.nvim_win_get_cursor(0)[1] - 1
	local block

	for id, node in query:iter_captures(root, bufnr) do
		local name = query.captures[id]
		if name == "block" then
			block = node
		elseif vim.treesitter.get_node_text(node, bufnr) == "mermaid" then
			local start_row, _, end_row, end_col = block:range()
			local last_row = end_col == 0 and end_row - 1 or end_row
			if cursor_row < start_row or cursor_row > last_row then
				for row = start_row + 1, last_row do
					vim.api.nvim_buf_set_extmark(bufnr, M.ns, row, 0, { conceal_lines = "" })
				end
			end
		end
	end
end

---Keep mermaid blocks hidden in a buffer until the cursor enters them.
---@param bufnr integer
function M.attach(bufnr)
	vim.api.nvim_create_autocmd({ "BufWinEnter", "CursorMoved", "CursorMovedI", "TextChanged", "InsertLeave" }, {
		buffer = bufnr,
		group = vim.api.nvim_create_augroup("mermaid-conceal-" .. bufnr, { clear = true }),
		callback = function()
			M.update(bufnr)
		end,
	})
	M.update(bufnr)
end

return M
