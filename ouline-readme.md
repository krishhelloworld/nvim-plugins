
-- provieders/
local M = {}

M.name = 'markdown_extend'

local function make_symbol(name, kind, line, end_col)
  local range = {
    start = { line = line, character = 0 },
    ['end'] = { line = line, character = end_col },
  }

  return {
    name = name,
    kind = kind,
    range = range,
    selectionRange = range,
    children = {},
  }
end

local function add_child(parent, child)
  table.insert(parent.children, child)
end

function M.supports_buffer(bufnr)
  return vim.bo[bufnr].filetype == 'markdown' or vim.bo[bufnr].filetype == 'md'
end

function M.request_symbols(callback, opts)
  local bufnr = opts and opts.bufnr or vim.api.nvim_get_current_buf()
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  -- vim.notify('markdown_extend provider is running', vim.log.levels.INFO)
  local roots = {}
  local stack = {
    { children = roots, level = 0 },
  }

  local heading_kinds = {
    [1] = 'Module',
    [2] = 'Class',
    [3] = 'Function',
    [4] = 'Method',
    [5] = 'Constant',
    [6] = 'Property',
  }

  for i, line in ipairs(lines) do
    local lnum = i - 1
    local hashes, title = line:match('^%s*(#+)%s+(.+)%s*$')

    if hashes and #hashes <= 6 then
      local level = #hashes
      title = title:gsub('%s+#+%s*$', '')

      while #stack > 1 and stack[#stack].level >= level do
        table.remove(stack)
      end

      local node = make_symbol(title, heading_kinds[level], lnum, #line)
      node.level = level

      add_child(stack[#stack], node)
      stack[#stack + 1] = node
    else
      local parent = stack[#stack]

      local checked, task = line:match('^%s*[-+*]%s+%[([ xX])%]%s*(.-)%s*$')

      if not checked then
        checked, task = line:match('^%s*%d+[.)]%s+%[([ xX])%]%s*(.-)%s*$')
      end

      if checked then
        local done = checked:lower() == 'x'
        local label = vim.trim(task or '')

        if label == '' then
          label = 'Empty task'
        end

        local node = make_symbol(label, done and 'EnumMember' or 'Event', lnum, #line)

        node.detail = done and 'Completed task' or 'Open task'
        add_child(parent, node)
      else
        local quote = line:match('^%s*>%s?(.*)$')

        if quote then
          local node =
            make_symbol('❯ ' .. (quote ~= '' and quote or 'Blockquote'), 'String', lnum, #line)

          node.detail = 'Blockquote'
          add_child(parent, node)
        end
      end
    end
  end

  callback(roots, opts)
end

return M
