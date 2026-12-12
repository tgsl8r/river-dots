
# ░▀▀█░█▀▀░█░█░█▀▀░█▀█░█░█░
# ░▄▀░░▀▀█░█▀█░█▀▀░█░█░▀▄▀░
# ░▀▀▀░▀▀▀░▀░▀░▀▀▀░▀░▀░░▀░░


export ZDOTDIR=~/.config/zsh

# Apps
export FZF_DEFAULT_OPTS=""
export FZF_DEFAULT_COMMAND="fd --type f"

# XDG
export XDG_CONFIG_HOME=~/.config
export XDG_CACHE_HOME=~/.cache
export XDG_DATA_HOME=~/.local/share
export XDG_STATE_HOME=~/.local/state
export XDG_PROJECTS_DIR=~/projects

# Custom
export GNUPGHOME=$XDG_DATA_HOME/gnupg
export REPO_HOME=$XDG_CACHE_HOME/repos
export DOTFILES=$HOME/.dotfiles

# History
# Kept out of ~/.config so it never ends up in the dotfiles worktree.
export HISTFILE="$XDG_STATE_HOME/zsh/history"
export HISTSIZE=10000
export SAVEHIST=10000

# Ensure path arrays do not contain duplicates.
typeset -gU fpath path cdpath

# Set the list of directories that cd searches.
cdpath=(
  $REPO_HOME
  $XDG_PROJECTS_DIR(N/)
  $XDG_PROJECTS_DIR/tslater(N/) 
  $XDG_PROJECTS_DIR/obc(N/)
  $cdpath
)

# Set the list of directories that Zsh searches for programs.
path=(
  # core
  $HOME/{,s}bin(N)
  /usr/local/{,s}bin(N)
  $HOME/.local/{,s}bin(N)
  # apps
  /usr/local/go/bin(N)
  ${GOPATH:-$HOME/go}/bin 
  $HOME/.ghcup/bin(N)
  $HOME/.cargo/bin(N)
  $HOME/.gem/ruby/*/bin(N)
  # path
  $path
)

# Apps
export TERMINAL=foot
export EDITOR=nvim
export VISUAL=nvim
export PAGER=less

# Misc
export KEYTIMEOUT=1

# Use `< file` to quickly view the contents of any file.
: ${READNULLCMD:=$PAGER}
