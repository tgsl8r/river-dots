
# ░▀▀█░█▀▀░█░█░█▀▄░█▀▀░
# ░▄▀░░▀▀█░█▀█░█▀▄░█░░░
# ░▀▀▀░▀▀▀░▀░▀░▀░▀░▀▀▀░


## Config files
source "${ZDOTDIR}/aliases.zsh"
source "${ZDOTDIR}/scripts.zsh"
source "${ZDOTDIR}/completion.zsh"

[[ -f $ZDOTDIR/work.zsh ]] && source "${ZDOTDIR}/work.zsh"

## Apps
# starship prompt (config: ~/.config/starship.toml)
(( $+commands[starship] )) && eval "$(starship init zsh)"
# fzf (completion and key bindings)
(( $+commands[fzf] )) && source <(fzf --zsh)
# mise (tool version manager; reads mise.toml and .tool-versions)
(( $+commands[mise] )) && eval "$(mise activate zsh)"
# git
source "${ZDOTDIR}/plugins/git.zsh"
# tmux
source "${ZDOTDIR}/plugins/tmux.zsh"
# cargo
[[ -f $HOME/.cargo/env ]] && source "$HOME/.cargo/env"
# pyenv
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
[[ -d $PYENV_ROOT/bin ]] && eval "$(pyenv init -)"

## Shell options
unsetopt beep
[[ -d ${HISTFILE:h} ]] || mkdir -p ${HISTFILE:h}
setopt SHARE_HISTORY        # Write each command immediately and share it between sessions
setopt autocd               # cd without cd command
setopt HIST_SAVE_NO_DUPS    # Do not add duplicate entries to history
setopt AUTO_PUSHD           # Push the current directory visited onto the stack
setopt PUSHD_IGNORE_DUPS    # Do not add duplicate directories to the stack
setopt PUSHD_SILENT         # Do not print the directory stack after pushd or popd

# ZLE options
autoload -Uz edit-command-line
zle -N edit-command-line

# keybinds
bindkey -M vicmd v edit-command-line
bindkey -v '^?' backward-delete-char
bindkey -M viins "^A" beginning-of-line
bindkey -M vicmd "^A" beginning-of-line
bindkey -M viins "^E" end-of-line
bindkey -M vicmd "^E" end-of-line

# GPG pinentry needs the current terminal (interactive shells only).
export GPG_TTY=$TTY

# Syntax highlighting: must be sourced last, after every widget and keybinding.
[[ -r /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] &&
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
