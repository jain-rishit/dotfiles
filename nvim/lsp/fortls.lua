return {
  cmd = { 'fortls', '--hover_signature', '--use_signature_help' },
  filetypes = { 'fortran' },
  root_dir = function(buf, on_dir)
    local root = vim.fs.root(buf, {
      { '.fortls', '.fortlsrc', '.fortls.json', 'fpm.toml' },
      { 'CMakeLists.txt', 'Makefile' },
      '.git',
    })
    on_dir(root or vim.fs.dirname(vim.api.nvim_buf_get_name(buf)))
  end,
}
