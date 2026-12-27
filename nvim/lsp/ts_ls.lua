return {
  cmd = { 'typescript-language-server', '--stdio' },
  filetypes = { 'javascript', 'javascriptreact' },
  root_markers = { { 'jsconfig.json', 'tsconfig.json', 'package.json' }, '.git' },
  init_options = {
    tsserver = {
      -- Use a project's own tsserver first, then Neovim's private installation.
      fallbackPath = vim.fs.joinpath(
        vim.fn.stdpath('data'),
        'tsserver',
        'node_modules',
        'typescript',
        'lib',
        'tsserver.js'
      ),
    },
  },
}
