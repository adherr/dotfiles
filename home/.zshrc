# uniquify PATH
typeset -U -g PATH path
# tracked OS/tool fragments (conf.d/macos.zsh is skipped on Linux by bin/link)
for f in ~/.config/zsh/conf.d/*.zsh(N); do source $f; done
# 1Password SSH agent (on macOS, bin/1password-agent-link puts the socket here)
[[ -S ~/.1password/agent.sock ]] && export SSH_AUTH_SOCK=~/.1password/agent.sock

# my stuff
path=( $HOME/bin $HOME/.local/bin $path )

# Enable persistent history
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000

setopt APPEND_HISTORY
setopt EXTENDED_HISTORY
setopt HIST_IGNORE_SPACE
setopt HIST_SAVE_NO_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS

# Configure the push directory stack (most people don't need this)
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT

setopt INTERACTIVE_COMMENTS

# Emacs keybindings
bindkey -e

# Empty WORDCHARS: every non-alphanumeric char is a word boundary, so word motion
# stops at each URI delimiter (/ . ? & = : # @ % ; - _ etc.).
# zsh default is: *?_-.[]~=/&;!#$%^(){}<>
WORDCHARS=''

# Emacs-style word motion. zsh's emacs-forward-word lands at the START of the next
# word (past the whitespace); true emacs M-f stops at the END of the current word,
# before the whitespace. No built-in widget does that, so roll our own for M-f.
# (M-b: emacs-backward-word already matches emacs, cursor at start of word.)
_word_char() { [[ $1 == [[:alnum:]] ]] || [[ -n $1 && $WORDCHARS == *"$1"* ]] }
forward-word-end() {                       # emacs M-f: to end of current/next word
  local i=$(( CURSOR + 1 )) n=${#BUFFER}
  while (( i <= n )); do _word_char "${BUFFER[i]}" && break; (( i++ )); done   # skip separators
  while (( i <= n )); do _word_char "${BUFFER[i]}" || break; (( i++ )); done   # over the word
  (( CURSOR = i - 1 ))
}
zle -N forward-word-end
bindkey "^[f" forward-word-end
bindkey "^[F" forward-word-end
bindkey "^[b" emacs-backward-word
bindkey "^[B" emacs-backward-word
# TODO(maybe): emacs subword-mode style motion (split camelCase humps, e.g.
# getHTTPResponse -> get|HTTP|Response). Needs custom forward/backward-subword
# ZLE widgets (~30 lines, char-scanning); not built in. Punctuation boundaries
# above are enough for now.

# empty ALTERNATE_EDITOR: emacsclient starts a daemon if none is running
export EDITOR='emacsclient -c'
export VISUAL=$EDITOR
export ALTERNATE_EDITOR=''

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

export LESS='-R'
alias ls='ls --color=auto'

# Emacs aliases
alias en='emacsclient -n'
alias ec='emacsclient -c'
alias ecn='emacsclient -n -c'

e() {
  if [[ "${${INSIDE_EMACS-}%%,*}" = 'ghostel' ]]; then
    local f
    for f in "${@:-.}"; do ghostel_cmd find-file-other-window "${f:A}"; done
  else
    emacsclient -n "${@:-.}"
  fi
}

# tmux
alias tmux='TERM=xterm-256color tmux'

# Ruby aliases
alias be='bundle exec'

# docker aliases
alias drmi='docker rmi $(docker images -f dangling=true -q)'
alias drmc='docker rm $(docker ps -a -f status=exited -q)'
alias dc='docker compose'

# colorize commands as they are typed
# source /usr/local/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# shell options
setopt no_hup
setopt extended_glob

# Initialize completion
fpath+=("$HOME/.local/share/zsh/site-functions") # mise completion --install
autoload -U compinit; compinit
# for scripts that use the bash `complete` function
autoload -U +X bashcompinit && bashcompinit

# Orderless-ish completion: case-insensitive, then match anywhere in the word
# (not just as a prefix) — mirrors fish's default fuzzy completion behavior.
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'

# iex
export ERL_AFLAGS="-kernel shell_history enabled -kernel shell_history_file_bytes 2097152"

# Direnv
command -v direnv >/dev/null && eval "$(direnv hook zsh)"

# mise; before starship/fzf/zoxide, which come from mise on some machines
eval "$(mise activate zsh)"

# starship prompt
eval "$(starship init zsh)"

# Set up fzf key bindings and fuzzy completion.
# 2>/dev/null silences fzf's harmless "can't change option: zle" — its init
# snapshots/restores the whole $options array, and the read-only `zle` option
# can't be reassigned. Widgets/bindings still load fine.
source <(fzf --zsh) 2>/dev/null

# Set up zoxide to move between folders efficiently. Must be after starship
eval "$(zoxide init zsh)"
# _ZO_DOCTOR=0 moved to ~/.zshenv so it also reaches non-interactive subshells
# zoxide suggested by bbatsov https://batsov.com/articles/2025/06/12/zoxide-tips-and-tricks/
alias cd='z'
alias j='z'
alias jj='zi'

# nix devenv
command -v devenv >/dev/null && eval "$(devenv hook zsh)"

# untracked per-machine/per-client config, never committed
for f in ~/.config/zsh/local.d/*.zsh(N); do source $f; done
