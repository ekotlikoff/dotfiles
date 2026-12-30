### Description

Developer dotfiles for macOS and Linux.

### Components
- Alacritty terminal emulator ([alacritty/alacritty.toml.symlink](alacritty/alacritty.toml.symlink), Gruvbox dark theme in [alacritty/color.toml](alacritty/color.toml))
- Vim text editor
  - Mostly config and vimscript plugins other than CoC (skipped automatically when `node` is absent) and fzf:
    - [CoC](https://github.com/neoclide/coc.nvim) for multi-language LSP support ([maps](vim/vim.symlink/plugin/coc.vim): `gd`, `gr`, etc.)
    - [vim-go](https://github.com/fatih/vim-go) for Go commands `,c`, `,t` and quickfix parsing
    - [fzf](https://github.com/junegunn/fzf) and [fzf.vim](https://github.com/junegunn/fzf.vim) for fuzzy finding
    - [vim-vinegar](https://github.com/tpope/vim-vinegar) and [vim-eunuch](https://github.com/tpope/vim-eunuch) for netrw improvements and `:Move`
    - [vim-commentary](https://github.com/tpope/vim-commentary) for `gc`
    - [vim-fugitive](https://github.com/tpope/vim-fugitive) for `:Git`
    - [vim-surround](https://github.com/tpope/vim-surround) for `cs"'` and `ysiw"`
    - [vim-speeddating](https://github.com/tpope/vim-speeddating) for `C-S` and `C-X` ([configured](vim/vim.symlink/plugin/speeddating.vim) off `C-A` for tmux)
    - [vim-sleuth](https://github.com/tpope/vim-sleuth) for auto tab sizing
    - [vim-unimpaired](https://github.com/tpope/vim-unimpaired) for `[f`, `[x`, `[e`, `[ `, etc.
    - [vim-repeat](https://github.com/tpope/vim-repeat) for `.` support with surround/speeddating/unimpaired
    - [vim-highlightedyank](https://github.com/machakann/vim-highlightedyank) for visual yank feedback
    - [splitjoin.vim](https://github.com/AndrewRadev/splitjoin.vim) for `gS` and `gJ`
- Tmux terminal multiplexer
  - Vim-like navigation and copy-mode bindings ([tmux/config/vim.conf](tmux/config/vim.conf))
- ZSH shell
  - [typewritten](https://github.com/reobin/typewritten) prompt
  - [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting) for syntax highlighting
  - [fzf](https://github.com/junegunn/fzf) for `/` history search, `^F` file search, and `^G` ripgrep search
  - [glow](https://github.com/charmbracelet/glow) for rendering markdown
  - Vi-mode readline where `v` opens `$EDITOR`
- Clipboard helpers (`pbcopy`/`pbpaste` on Linux via [bin/clip-copy](bin/clip-copy) and [bin/clip-paste](bin/clip-paste))
- [Git configs](git/gitconfig.symlink)
- [macOS defaults](macos/setdefaults) and launch agents ([macos/install](macos/install))

### Special files

- **bin/** Added to `$PATH`
- **topic/install** Run by `bin/dot`
- **topic/\*.symlink** Symlinked into `$HOME/.<name>` by `bin/dot`
- **topic/path.zsh** Loaded first by [zshrc.symlink](zsh/zshrc.symlink) before `compinit`
- **topic/\*.zsh** Loaded into zsh
- **topic/completion.zsh** Loaded last after `compinit`

### Installation

1. Clone the repo: `git clone https://github.com/ekotlikoff/dotfiles.git $HOME/.dotfiles`
2. Run `~/.dotfiles/bin/dot` (optional flags: `--skip-existing`, `--update-submodules`)

Credit to https://github.com/holman/dotfiles for the structure
