-- tests/mermaid_conceal_spec.lua
-- Tests that mermaid code is hidden unless the cursor is inside the block

local T = MiniTest.new_set()

-- Buffer lines (1-based): 1 title, 2 blank, 3 fence+info, 4-5 body, 6 closing fence, 7 blank, 8 trailing text
local LINES = {
  '# Title',
  '',
  '```mermaid',
  'graph TD',
  'A --> B',
  '```',
  '',
  'after',
}

local function make_buffer(cursor_row)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, LINES)
  vim.bo[buf].filetype = 'markdown'
  vim.api.nvim_set_current_buf(buf)
  vim.api.nvim_win_set_cursor(0, { cursor_row, 0 })
  return buf
end

-- Returns the set of 1-based rows that carry a conceal_lines extmark
local function concealed_rows(buf)
  local ns = require('mermaid-conceal').ns
  local rows = {}
  for _, mark in ipairs(vim.api.nvim_buf_get_extmarks(buf, ns, 0, -1, { details = true })) do
    if mark[4].conceal_lines ~= nil then
      rows[#rows + 1] = mark[2] + 1
    end
  end
  table.sort(rows)
  return rows
end

T['conceal'] = MiniTest.new_set()

T['conceal']['hides body and closing fence when cursor is outside'] = function()
  local buf = make_buffer(8)
  require('mermaid-conceal').update(buf)
  MiniTest.expect.equality(concealed_rows(buf), { 4, 5, 6 })
end

T['conceal']['keeps the info line visible for the image anchor'] = function()
  local buf = make_buffer(1)
  require('mermaid-conceal').update(buf)
  MiniTest.expect.equality(vim.tbl_contains(concealed_rows(buf), 3), false)
end

T['conceal']['shows everything when cursor is inside the block'] = function()
  local buf = make_buffer(4)
  require('mermaid-conceal').update(buf)
  MiniTest.expect.equality(concealed_rows(buf), {})
end

T['conceal']['re-hides after the cursor leaves the block'] = function()
  local buf = make_buffer(4)
  local m = require('mermaid-conceal')
  m.update(buf)
  vim.api.nvim_win_set_cursor(0, { 8, 0 })
  m.update(buf)
  MiniTest.expect.equality(concealed_rows(buf), { 4, 5, 6 })
end

T['conceal']['ignores non-mermaid fenced blocks'] = function()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, { '```lua', 'print(1)', '```', 'x' })
  vim.bo[buf].filetype = 'markdown'
  vim.api.nvim_set_current_buf(buf)
  vim.api.nvim_win_set_cursor(0, { 4, 0 })
  require('mermaid-conceal').update(buf)
  MiniTest.expect.equality(concealed_rows(buf), {})
end

return T
