" Solarized
let g:solarized_termcolors=256
set background=dark
colorscheme solarized
set number
set cursorline

" Highlight trailing whitespace across all windows, without flashing while typing in Insert mode.
highlight RedundantSpaces ctermbg=grey guibg=grey
augroup TrailingWhitespace
  autocmd!
  autocmd ColorScheme * highlight RedundantSpaces ctermbg=grey guibg=grey
  autocmd BufWinEnter * match RedundantSpaces /\s\+$/
  autocmd InsertEnter * match RedundantSpaces /\s\+\%#\@<!$/
  autocmd InsertLeave * match RedundantSpaces /\s\+$/
  autocmd BufWinLeave * call clearmatches()
augroup END
