" System clipboard integration via clip-copy / clip-paste.
" Uses SSH Unix-socket forwarding on Linux (falling back to xclip) and native pbcopy/pbpaste on macOS.
" Keeps Vim startup instant (no synchronous X11 connection) with zero idle polling.

" Prevent Vim from connecting to X11 synchronously on startup.
set clipboard=exclude:.*

let s:clip_copy = executable('clip-copy') ? 'clip-copy' : expand('~/.dotfiles/bin/clip-copy')
let s:clip_paste = executable('clip-paste') ? 'clip-paste' : expand('~/.dotfiles/bin/clip-paste')

if executable(s:clip_copy) && executable(s:clip_paste)

  let s:fetch_active = 0
  let s:copy_active = 0
  let s:copy_seq = 0
  let s:clip_output = ''
  let s:last_synced = ''

  " Asynchronously push yanks to the system clipboard.
  function! s:AsyncClipCopy()
    if v:event.regname == '' || v:event.regname == '+' || v:event.regname == '*'
      let l:content = join(v:event.regcontents, "\n")
      let s:copy_seq += 1
      let l:seq = s:copy_seq
      let l:job = job_start([s:clip_copy], {
            \ 'in_io': 'pipe',
            \ 'exit_cb': {j, s -> s:OnCopyExit(s, l:seq, l:content)}
            \ })
      if job_status(l:job) ==# 'fail'
        return
      endif
      let s:copy_active += 1
      let l:ch = job_getchannel(l:job)
      if ch_status(l:ch) ==# 'open'
        call ch_sendraw(l:ch, l:content)
        call ch_close_in(l:ch)
      endif
    endif
  endfunction

  function! s:OnCopyExit(exit_status, seq, content)
    let s:copy_active = max([0, s:copy_active - 1])
    if a:exit_status == 0 && a:seq == s:copy_seq
      let s:last_synced = a:content
    endif
  endfunction

  " Asynchronously refresh registers on FocusGained (e.g. for <C-r>+ or :echo @+).
  function! s:AsyncClipFetch()
    if s:fetch_active || s:copy_active > 0 | return | endif
    let s:fetch_active = 1
    let s:clip_output = ''
    let l:seq = s:copy_seq

    let l:job = job_start([s:clip_paste], {
          \ 'out_mode': 'raw',
          \ 'out_cb': {j, d -> s:AppendClipOutput(d)},
          \ 'exit_cb': {j, s -> s:UpdateClipboardRegister(s, l:seq)}
          \ })
    if job_status(l:job) ==# 'fail'
      let s:fetch_active = 0
    endif
  endfunction

  function! s:AppendClipOutput(chunk)
    let s:clip_output .= a:chunk
  endfunction

  function! s:UpdateClipboardRegister(exit_status, seq)
    let s:fetch_active = 0
    if a:seq != s:copy_seq || s:copy_active > 0 | return | endif
    if a:exit_status == 0 && !empty(s:clip_output) && s:clip_output !=# s:last_synced
      let s:last_synced = s:clip_output
      call setreg('+', s:clip_output)
      call setreg('*', s:clip_output)
      call setreg('"', s:clip_output)
    endif
  endfunction

  " Synchronous fetch on paste: only overwrites '"' when external clipboard changed,
  " preserving Vim's native linewise yy/dd register type for local yanks.
  function! s:SyncFromSystem(force)
    if !a:force && s:copy_active > 0
      return
    endif
    let l:res = system(shellescape(s:clip_paste))
    if v:shell_error != 0
      return
    endif
    if a:force
      let s:last_synced = l:res
      call setreg('+', l:res)
      call setreg('*', l:res)
      if !empty(l:res)
        call setreg('"', l:res)
      endif
    elseif !empty(l:res) && l:res !=# s:last_synced
      let s:last_synced = l:res
      call setreg('+', l:res)
      call setreg('*', l:res)
      call setreg('"', l:res)
    endif
  endfunction

  function! s:PasteExpr(cmd)
    if v:register ==# '+' || v:register ==# '*'
      call s:SyncFromSystem(1)
    elseif v:register ==# '"'
      call s:SyncFromSystem(0)
    endif
    return a:cmd
  endfunction

  command! SyncClipboard call s:SyncFromSystem(1)

  nnoremap <expr> p <SID>PasteExpr('p')
  nnoremap <expr> P <SID>PasteExpr('P')
  xnoremap <expr> p <SID>PasteExpr('p')
  xnoremap <expr> P <SID>PasteExpr('P')

  augroup AsyncSystemClipboard
    autocmd!
    autocmd TextYankPost * call s:AsyncClipCopy()
    autocmd FocusGained * call s:AsyncClipFetch()
  augroup END

  " Teach Vim to interpret Alacritty/Tmux focus tracking escape sequences.
  if &term =~# '^screen' || &term =~# '^tmux' || &term =~# '^xterm'
    let &t_fe = "\<Esc>[?1004h"
    let &t_fd = "\<Esc>[?1004l"
    execute "set <FocusGained>=\<Esc>[I"
    execute "set <FocusLost>=\<Esc>[O"
  endif

endif
