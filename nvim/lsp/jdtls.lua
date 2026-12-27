return {
  filetypes = { 'java' },
  root_dir = function(buf, on_dir)
    local root = vim.fs.root(buf, {
      { 'settings.gradle', 'settings.gradle.kts', 'mvnw', 'gradlew' },
      { 'pom.xml', 'build.gradle', 'build.gradle.kts', '.project' },
      '.git',
    })
    on_dir(root or vim.fs.dirname(vim.api.nvim_buf_get_name(buf)))
  end,
  cmd = function(dispatchers, config)
    -- Eclipse keeps a separate workspace for each project.
    local id = vim.fn.sha256(config.root_dir):sub(1, 16)
    local data = vim.fs.joinpath(vim.fn.stdpath('cache'), 'jdtls', id)
    return vim.lsp.rpc.start(
      { 'jdtls', '-data', data },
      dispatchers,
      { cwd = config.root_dir }
    )
  end,
}
