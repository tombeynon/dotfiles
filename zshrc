# ~/.zshrc — plugin-free, Homebrew-based

# --- Homebrew ----------------------------------------------------------------
eval "$(/opt/homebrew/bin/brew shellenv)"

# --- Options & history -------------------------------------------------------
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt share_history hist_ignore_all_dups hist_ignore_space hist_reduce_blanks extended_history
setopt auto_cd auto_pushd pushd_ignore_dups interactive_comments no_beep
KEYTIMEOUT=1
bindkey -e
WORDCHARS=${WORDCHARS//\/}  # Ctrl-W stops at path separators

# Up/down search history by what's already typed
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search

# --- Completion --------------------------------------------------------------
fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)
autoload -Uz compinit
# Full security check at most once a day; otherwise use the cached dump
_zcompdump_stale=(~/.zcompdump(N.mh+24))
if (( $#_zcompdump_stale )) || [[ ! -e ~/.zcompdump ]]; then compinit; else compinit -C; fi
unset _zcompdump_stale
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
# Colours for macOS ls (CLICOLOR/LSCOLORS) and the matching set for completion
# menus (LS_COLORS). Same as oh-my-zsh: bold cyan directories, purple symlinks,
# red executables.
export CLICOLOR=1
export LSCOLORS='Gxfxcxdxbxegedabagacad'
export LS_COLORS='di=1;36:ln=35:so=32:pi=33:ex=31:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=30;43'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# --- Environment -------------------------------------------------------------
export EDITOR=nvim
export VISUAL=nvim
export DISABLE_AUTO_TITLE=true
export SSH_AUTH_SOCK=~/Library/Group\ Containers/2BUA8C4S2C.com.1password/t/agent.sock
export GOPATH=$HOME/go

typeset -U path
path=(
  ./bin
  ./node_modules/.bin
  $HOME/bin
  $HOME/.local/bin
  $HOMEBREW_PREFIX/opt/libpq/bin
  $path
  $GOPATH/bin
)

# --- Runtimes ----------------------------------------------------------------
# Ruby
eval "$(rbenv init - zsh)"

# Go
[[ -s ~/.gvm/scripts/gvm ]] && source ~/.gvm/scripts/gvm

# Node: nvm is slow to load, so put the default version on PATH now and only
# load nvm itself the first time it's called.
export NVM_DIR="$HOME/.nvm"
if [[ -r $NVM_DIR/alias/default ]]; then
  _nvm_default_bin=($NVM_DIR/versions/node/v$(<$NVM_DIR/alias/default)*/bin(Nn[-1]))
  (( $#_nvm_default_bin )) && path=($_nvm_default_bin $path)
  unset _nvm_default_bin
fi
nvm() {
  unfunction nvm
  source "$HOMEBREW_PREFIX/opt/nvm/nvm.sh"
  source "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm"
  nvm "$@"
}

# --- Prompt ------------------------------------------------------------------
# λ [host] dir branch* →
# Host only over SSH; * means uncommitted or untracked changes; arrow is red if
# the last command failed.
autoload -Uz vcs_info
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' formats ' %F{red}%b'
zstyle ':vcs_info:git:*' actionformats ' %F{red}%b|%a'
zstyle ':vcs_info:git*+set-message:*' hooks git-dirty
+vi-git-dirty() {
  [[ -n $(git status --porcelain --ignore-submodules=dirty 2>/dev/null | head -1) ]] &&
    hook_com[branch]+='*'
}
precmd_functions+=(vcs_info)
setopt prompt_subst
[[ -n $SSH_CONNECTION ]] && _prompt_host='%m ' || _prompt_host=''
PROMPT='%F{yellow}λ ${_prompt_host}%F{green}%c${vcs_info_msg_0_} %(?.%F{yellow}.%F{red})→%f '

# --- fzf ---------------------------------------------------------------------
export FZF_DEFAULT_COMMAND='rg --files --hidden --glob "!.git"'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
source <(fzf --zsh)
bindkey '^G' fzf-cd-widget

# --- Aliases & functions -----------------------------------------------------
alias vi=nvim
alias vim=nvim
alias grep='grep --color=auto'

# git
alias g=git
alias ga='git add'
alias gc='git commit -v'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gd='git diff'
alias gl='git pull'
alias gp='git push'
alias gst='git status'
alias glog='git log --oneline --decorate --graph'
# Delete local branches already merged into the current one (keeps main/master/develop)
alias gbda='git branch --no-color --merged | grep -vE "^([+*]|[[:space:]]*(main|master|develop)[[:space:]]*$)" | xargs -r git branch -d'

# tmux
alias ta='tmux attach -t'
alias tl='tmux list-sessions'
alias tks='tmux kill-session -t'

# New tmux session named after the argument, or the current directory
tn() {
  tmux new-session -s "${1:-${PWD:t}}" -n main
}

# --- iTerm2 ------------------------------------------------------------------
# Installed and kept up to date by iTerm2 (iTerm2 > Install Shell Integration)
[[ -r ~/.iterm2_shell_integration.zsh ]] && source ~/.iterm2_shell_integration.zsh

# --- Local overrides (untracked: machine-specific settings, tokens, work paths)
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local

# --- Plugins (syntax highlighting must be last) ------------------------------
source $HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source $HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
