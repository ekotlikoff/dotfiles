function! s:FzfFiles() abort
  let l:blocked = $FZF_BLOCKED_DIRS_REGEX
  let l:cwd = getcwd()
  if !empty(l:blocked) && l:cwd =~# '\v' . l:blocked
    echohl WarningMsg
    echomsg 'Files: disabled at large root (' . l:cwd . '); :cd into a subdirectory first'
    echohl None
    return
  endif
  Files
endfunction
nnoremap <silent> <C-f> :call <SID>FzfFiles()<CR>

function! s:GitGrep(query, bang) abort
  let l:root = systemlist('git rev-parse --show-toplevel')
  if v:shell_error || empty(l:root)
    echohl WarningMsg | echomsg 'GGrep: not inside a git repository' | echohl None
    return
  endif
  call fzf#vim#grep(
    \ 'git grep --line-number -- ' . shellescape(a:query), 0,
    \ fzf#vim#with_preview({'dir': l:root[0]}), a:bang)
endfunction
command! -bang -nargs=* GGrep call <SID>GitGrep(<q-args>, <bang>0)
