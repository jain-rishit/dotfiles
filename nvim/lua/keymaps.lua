vim.g.mapleader = ' '

vim.keymap.set('n', '<C-S>', '<cmd>wall<CR>', { desc = 'Save all modified buffers' })
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>', { desc = 'Clear search highlight' })

vim.keymap.set('n', 'n', 'nzz', { desc = 'Centered cursor while jumping next' })
vim.keymap.set('n', 'N', 'Nzz', { desc = 'Centered cursor while jumping prev' })

vim.keymap.set('n', 'J', 'mzJ`z', { desc = 'Keep cursor location while joining lines' })

vim.keymap.set('n', 'c*', '*Ncgn', { desc = 'Change all occurrences of a word' })

vim.keymap.set('v', '<M-Down>', ":m '>+1<CR>gv=gv", { desc = 'Move selected lines down' })
vim.keymap.set('v', '<M-Up>', ":m '<-2<CR>gv=gv", { desc = 'Move selected lines up' })

vim.keymap.set('n', '<leader>m', '<cmd>make<CR>', { desc = 'Run [m]ake' })

vim.keymap.set(
  'i',
  '<CR>',
  function()
    local cancel = vim.fn.pumvisible() == 1 and vim.keycode('<C-e>') or ''
    return cancel .. require('nvim-autopairs').autopairs_cr()
  end,
  {
    expr = true,
    replace_keycodes = false,
    desc = 'Dismiss completion and split pairs on Enter',
  }
)

vim.keymap.set('i', '<Tab>', function()
  if vim.fn.pumvisible() == 1 then
    local selected = vim.fn.complete_info({ 'selected' }).selected
    return selected == -1 and '<C-n><C-y>' or '<C-y>'
  end
  if vim.snippet.active({ direction = 1 }) then
    return '<Cmd>lua vim.snippet.jump(1)<CR>'
  end
  return '<Tab>'
end, { expr = true, silent = true, desc = 'Accept completion, jump in snippet, or indent' })
