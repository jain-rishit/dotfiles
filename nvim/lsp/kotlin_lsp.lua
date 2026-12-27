return {
  cmd = { 'kotlin-language-server' },
  filetypes = { 'kotlin' },
  settings = {
    kotlin = {
      scripts = { enabled = true },
      -- Avoid a race between global indexing and completion in KLS 1.3.13.
      indexing = { enabled = false },
    },
  },
  root_dir = function(buf, on_dir)
    local root = vim.fs.root(buf, {
      { 'settings.gradle.kts', 'settings.gradle', 'workspace.json' },
      { 'build.gradle.kts', 'build.gradle', 'pom.xml' },
      '.git',
    })
    on_dir(root or vim.fs.dirname(vim.api.nvim_buf_get_name(buf)))
  end,
}
