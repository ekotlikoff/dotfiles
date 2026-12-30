" Put plugins and dictionaries in this dir (also on Windows)
let s:configDir = expand('~/.config')

if stridx(&runtimepath, s:configDir) == -1
  let &runtimepath .= ',' . s:configDir
endif

if has('persistent_undo')
  let s:myUndoDir = s:configDir . '/undo'
  if !isdirectory(s:configDir)
    call mkdir(s:configDir, 'p')
  endif
  if !isdirectory(s:myUndoDir)
    call mkdir(s:myUndoDir, 'p')
  endif
  let &undodir = s:myUndoDir
  set undofile
endif

set undolevels=1000         " How many undos
set undoreload=10000        " number of lines to save for undo
