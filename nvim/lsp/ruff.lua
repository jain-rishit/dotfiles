return {
  filetypes = { 'python' },
  root_dir = function(buf, on_dir)
    local root = vim.fs.root(buf, { 'pyproject.toml', 'ruff.toml', '.ruff.toml', '.git' })
    local local_exe = root and vim.fs.joinpath(root, '.venv', 'bin', 'ruff')
    if vim.fn.executable('ruff') == 1 or (local_exe and vim.fn.executable(local_exe) == 1) then
      on_dir(root)
    end
  end,
  cmd = function(dispatchers, config)
    local exe = 'ruff'

    -- Prefer the project's .venv version if it has one
    if config.root_dir then
      local venv_exe = vim.fs.joinpath(config.root_dir, '.venv', 'bin', 'ruff')
      if vim.fn.executable(venv_exe) == 1 then
        exe = venv_exe
      end
    end

    return vim.lsp.rpc.start({ exe, 'server' }, dispatchers, { cwd = config.root_dir })
  end,

  -- Outsource auto-complete to ty
  on_init = function(client)
    client.server_capabilities.hoverProvider = false
  end,
}
