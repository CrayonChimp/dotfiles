# ==========================================
# Completion
# ==========================================

autoload -Uz compinit
compinit

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' verbose yes
zstyle ':completion:*' group-name ''
zstyle ':completion:*' format '%F{#718B62}── %d ──%f'
zstyle ':completion:*' select-prompt '%SSelect completion: %p%s'

setopt AUTO_MENU
setopt COMPLETE_IN_WORD
setopt ALWAYS_TO_END

# ==========================================
# History
# ==========================================

HISTFILE="$HOME/.zsh_history"
HISTSIZE=20000
SAVEHIST=20000

setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt SHARE_HISTORY
setopt HIST_REDUCE_BLANKS

autoload -Uz up-line-or-beginning-search
autoload -Uz down-line-or-beginning-search

zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search

# ==========================================
# fzf
# ==========================================

export PATH="$HOME/.fzf/bin:$PATH"
source <(fzf --zsh)

export FZF_DEFAULT_OPTS="
--height=60%
--layout=reverse
--border=rounded
--info=inline
--color=fg:#51483D,bg:#EBE5D2,hl:#718B62
--color=fg+:#40372D,bg+:#DCD5C2,hl+:#718B62
--color=prompt:#718B62,pointer:#718B62,marker:#92734E
--color=spinner:#718B62,header:#92734E
"

# ==========================================
# Autosuggestions
# ==========================================

ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#A69A86'

source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# ==========================================
# zoxide
# ==========================================

eval "$(zoxide init zsh)"

# ==========================================
# Syntax Highlighting
# Keep this as the last plugin
# ==========================================

source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

ZSH_HIGHLIGHT_STYLES[path]='fg=#92734E'

# Prompt
PROMPT='%F{#168B83}%f %F{#8C8175}:%f '

# ==========================================
# WezTerm Integration
# ==========================================

__wezterm_report_pwd() {
    printf '\033]1337;SetUserVar=WEZTERM_CWD=%s\007' \
        "$(printf '%s' "$PWD" | base64 -w 0)"
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd __wezterm_report_pwd

# ==========================================
# Aliases
# ==========================================
function y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"

    yazi "$@" --cwd-file="$tmp"

    if [[ -f "$tmp" ]]; then
        local cwd="$(cat -- "$tmp")"
        if [[ -n "$cwd" && -d "$cwd" ]]; then
            cd -- "$cwd"
        fi
    fi

    rm -f -- "$tmp"
}

alias ls='eza --icons --group-directories-first'
alias ll='eza -lah --icons --git --group-directories-first'
alias la='eza -a --icons --group-directories-first'
alias lt='eza --tree --level=2 --icons'

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# Optional command aliases
alias bat='batcat'
alias fd='fdfind'

export BAT_THEME="GitHub"

# ==========================================
# Directory Navigation
# ==========================================

setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT

export PATH="$HOME/.local/bin:$PATH"

# Disable terminal flow control (Ctrl+S / Ctrl+Q)
stty -ixon

export PATH="$HOME/.dprint/bin:$PATH"
