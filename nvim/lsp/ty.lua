return {
  filetypes = { 'python' },
  root_dir = function(buf, on_dir)
    local root = vim.fs.root(buf, { 'ty.toml', 'pyproject.toml', '.git' })
    local local_exe = root and vim.fs.joinpath(root, '.venv', 'bin', 'ty')
    if vim.fn.executable('ty') == 1 or (local_exe and vim.fn.executable(local_exe) == 1) then
      on_dir(root)
    end
  end,
  cmd = function(dispatchers, config)
    local exe = 'ty'

    -- Prefer the project's .venv version if it has one
    if config.root_dir then
      local venv_exe = vim.fs.joinpath(config.root_dir, '.venv', 'bin', 'ty')
      if vim.fn.executable(venv_exe) == 1 then
        exe = venv_exe
      end
    end

    return vim.lsp.rpc.start({ exe, 'server' }, dispatchers, { cwd = config.root_dir })
  end,
}
