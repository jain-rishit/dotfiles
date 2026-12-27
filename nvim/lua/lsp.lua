-- Start only installed servers. The Python configs also check project environments.
for _, name in ipairs({
  'clangd', 'ts_ls', 'rust_analyzer', 'gopls', 'jdtls', 'kotlin_lsp',
  'fortls', 'lua_ls', 'stylua', 'ruff', 'ty',
}) do
  local cmd = vim.lsp.config[name].cmd
  local exe = type(cmd) == 'table' and cmd[1] or name
  if vim.fn.executable(exe) == 1 or name == 'ruff' or name == 'ty' then
    vim.lsp.enable(name)
  end
end

-- Enable auto-completion when an LSP server attaches to the buffer
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))

    if client:supports_method('textDocument/completion') then
      local provider = assert(client.server_capabilities.completionProvider)
      local chars = provider.triggerCharacters or {}

      for c in ('ABCDEFGHIJKLMNOPQRSTUVWXYZ_abcdefghijklmnopqrstuvwxyz'):gmatch('.') do
        if not vim.list_contains(chars, c) then
          table.insert(chars, c)
        end
      end

      provider.triggerCharacters = chars
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
      vim.keymap.set('i', '<C-Space>', vim.lsp.completion.get, {
        buffer = ev.buf,
        desc = 'Show LSP completions',
      })
    end
  end,
})

-- Run the LSP server's "organize imports" code action synchronously (if it has one)
local function organize_imports(client, bufnr)
  -- Only ask servers that have an organize-imports action
  local provider = client.server_capabilities.codeActionProvider
  local kinds = type(provider) == 'table' and provider.codeActionKinds or {}
  local supported = vim.iter(kinds):any(function(kind)
    return vim.startswith(kind, 'source.organizeImports')
  end)
  if not supported then
    return
  end

  local params = {
    textDocument = vim.lsp.util.make_text_document_params(bufnr),
    range = {
      start = { line = 0, character = 0 },
      ['end'] = { line = vim.api.nvim_buf_line_count(bufnr), character = 0 },
    },
    context = { only = { 'source.organizeImports' }, diagnostics = {} },
  }
  local response = client:request_sync('textDocument/codeAction', params, 1000, bufnr)

  for _, action in ipairs(response and response.result or {}) do
    -- Some servers (like ruff) only send the edit when asked to "resolve" the action
    if not action.edit then
      local resolved = client:request_sync('codeAction/resolve', action, 1000, bufnr)
      action = resolved and resolved.result or action
    end
    if action.edit then
      vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
    end
  end
end

-- fortls does not format source. Keep fixed-form Fortran in its original columns.
local function format_fortran(buf)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local form = vim.b[buf].fortran_fixed_source == 1 and '-ifixed' or '-ifree'
  if vim.fn.executable('findent') == 0 then
    vim.notify('Install findent to format Fortran.', vim.log.levels.WARN)
    return
  end
  local indent = '-i' .. vim.bo[buf].shiftwidth
  local result = vim
    .system({ 'findent', form, indent }, {
      stdin = table.concat(lines, '\n') .. '\n',
      text = true,
    })
    :wait(2000)
  if result.code ~= 0 or not result.stdout or result.stdout:sub(-1) ~= '\n' then
    vim.notify('findent failed. Saving without formatting.', vim.log.levels.WARN)
    return
  end
  local formatted = vim.split(result.stdout:sub(1, -2), '\n', { plain = true })
  if #formatted ~= #lines then
    vim.notify(
      'findent changed the line count. Skipping formatting.',
      vim.log.levels.WARN
    )
    return
  end
  for i, line in ipairs(formatted) do
    if vim.trim(line) ~= vim.trim(lines[i]) then
      vim.notify(
        'findent changed more than indentation. Skipping formatting.',
        vim.log.levels.WARN
      )
      return
    end
  end
  for i, line in ipairs(formatted) do
    if line ~= lines[i] then
      vim.api.nvim_buf_set_lines(buf, i - 1, i, false, { line })
    end
  end
end

-- Format on save. Keep import organization limited to the existing filetypes.
vim.api.nvim_create_autocmd('BufWritePre', {
  group = vim.api.nvim_create_augroup('my.lsp.format', {}),
  callback = function(ev)
    local ft = vim.bo[ev.buf].filetype
    if ft == 'fortran' then
      format_fortran(ev.buf)
      return
    end
    if vim.tbl_contains({ 'c', 'lua', 'python' }, ft) then
      for _, client in
        ipairs(
          vim.lsp.get_clients({ bufnr = ev.buf, method = 'textDocument/codeAction' })
        )
      do
        organize_imports(client, ev.buf)
      end
    end
    if
      #vim.lsp.get_clients({ bufnr = ev.buf, method = 'textDocument/formatting' }) > 0
    then
      vim.lsp.buf.format({ bufnr = ev.buf, timeout_ms = 2500 })
    end
  end,
})

-- Diagnostics
vim.diagnostic.config({
  signs = { text = { ERROR = '●', WARN = '●', INFO = '●', HINT = '●' } },
  jump = {
    on_jump = function(_, bufnr) -- Show the diagnostic modal when jumping with ]d / [d
      vim.diagnostic.open_float({ bufnr = bufnr, scope = 'cursor', focus = false })
    end,
  },
})
