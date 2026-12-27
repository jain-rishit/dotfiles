local projects = { 'Cargo.toml', 'rust-project.json' }

return {
  cmd = { 'rust-analyzer' },
  filetypes = { 'rust' },
  root_dir = function(buf, on_dir)
    local root = vim.fs.root(buf, { projects })
    on_dir(root or vim.fs.dirname(vim.api.nvim_buf_get_name(buf)))
  end,
  before_init = function(params, config)
    local root = config.root_dir
    if not root or vim.fs.root(root, { projects }) then
      return
    end
    -- Model loose Rust files as crates without running Cargo in unrelated folders.
    local crates = {}
    for name, kind in vim.fs.dir(root) do
      if kind == 'file' and name:match('%.rs$') then
        table.insert(crates, {
          root_module = vim.fs.joinpath(root, name),
          edition = '2024',
          deps = {},
        })
      end
    end
    if #crates > 0 then
      local rustc = vim
        .system({ 'rustc', '--print', 'sysroot' }, { cwd = root, text = true })
        :wait(2000)
      local sysroot = rustc.code == 0 and vim.trim(rustc.stdout) or nil
      params.initializationOptions = {
        linkedProjects = { { sysroot = sysroot, crates = crates } },
        checkOnSave = false,
      }
    end
  end,
}
