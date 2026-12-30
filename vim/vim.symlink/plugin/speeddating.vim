" <C-a> and <C-s> are tmux prefixes; prevent vim-speeddating from rebinding <C-a>
" or capturing tmux.vim's <Nop> as its numeric fallback, and expose increment via <leader>+.
let g:speeddating_no_mappings = 1
nnoremap <Plug>SpeedDatingFallbackUp <C-A>
nnoremap <Plug>SpeedDatingFallbackDown <C-X>

nmap <leader>+ <Plug>SpeedDatingUp
xmap <leader>+ <Plug>SpeedDatingUp
nmap <leader>- <Plug>SpeedDatingDown
xmap <leader>- <Plug>SpeedDatingDown
nmap <C-X> <Plug>SpeedDatingDown
xmap <C-X> <Plug>SpeedDatingDown
nmap d<leader>+ <Plug>SpeedDatingNowUTC
nmap d<C-X> <Plug>SpeedDatingNowLocal
