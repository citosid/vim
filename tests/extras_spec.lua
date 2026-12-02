-- tests/extras_spec.lua
-- Tests for remaining plugins (Step 15): markdown, colorizer, jwtools

local T = MiniTest.new_set()

T['render-markdown'] = MiniTest.new_set()

-- Test that render-markdown is loaded
T['render-markdown']['is loaded'] = function()
  local ok = pcall(require, 'render-markdown')
  MiniTest.expect.equality(ok, true)
end

T['diagram'] = MiniTest.new_set()

-- Find a plugin spec by its repo name in the markdown feature specs
local function find_spec(name)
  for _, spec in ipairs(require('plugins.features.markdown')) do
    if spec[1] == name then
      return spec
    end
  end
end

-- Test that diagram.nvim is declared for markdown buffers
T['diagram']['spec targets markdown'] = function()
  local spec = find_spec('3rd/diagram.nvim')
  MiniTest.expect.no_equality(spec, nil)
  MiniTest.expect.equality(spec.ft, { 'markdown' })
end

-- Test that diagram.nvim depends on image.nvim for display
T['diagram']['depends on image.nvim'] = function()
  local spec = find_spec('3rd/diagram.nvim')
  MiniTest.expect.no_equality(spec, nil)
  MiniTest.expect.equality(spec.dependencies, { '3rd/image.nvim' })
end

-- Test that mermaid is the configured renderer
T['diagram']['configures mermaid renderer'] = function()
  local spec = find_spec('3rd/diagram.nvim')
  MiniTest.expect.no_equality(spec, nil)
  MiniTest.expect.equality(spec.opts.renderer_options.mermaid.theme, 'dark')
end

T['colorizer'] = MiniTest.new_set()

-- Test that colorizer is loaded
T['colorizer']['is loaded'] = function()
  local ok = pcall(require, 'colorizer')
  MiniTest.expect.equality(ok, true)
end

-- Test that ColorizerToggle command exists
T['colorizer']['command exists'] = function()
  local commands = vim.api.nvim_get_commands({})
  MiniTest.expect.no_equality(commands['ColorizerToggle'], nil)
end

return T
