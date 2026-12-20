# ~/.bashrc

# Exit early for non-interactive shells (prevents breaking scp/sftp/rsync)
case $- in
    *i*) ;;
      *) return;;
esac

# Source system-wide bashrc (Debian/Ubuntu vs Fedora/RHEL)
if [ -f /etc/bash.bashrc ]; then
    . /etc/bash.bashrc        # Debian / Ubuntu / Linux Mint
elif [ -f /etc/bashrc ]; then
    . /etc/bashrc             # Fedora / RHEL / CentOS
fi

# History settings
HISTCONTROL=ignoreboth:erasedups  # Ignore duplicates and commands starting with a space
HISTSIZE=10000
HISTFILESIZE=20000
shopt -s histappend               # Append to history instead of overwriting on exit

# Shell options
shopt -s checkwinsize             # Update LINES/COLUMNS after window resize
shopt -s globstar 2>/dev/null     # Enable ** recursive globbing if supported

# Prepend directories to PATH without duplicates
add_to_path() {
    if [ -d "$1" ] && [[ ":$PATH:" != *":$1:"* ]]; then
        PATH="$1:$PATH"
    fi
}

add_to_path "$HOME/bin"
add_to_path "$HOME/.local/share/nvim/mason/bin"
add_to_path "$HOME/.cargo/bin"
add_to_path "$HOME/.local/bin"
if [ -d "/home/linuxbrew" ]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv bash)"
fi

if command -v vim >/dev/null 2>&1; then
    export EDITOR=vim
    export VISUAL=vim
    export SYSTEMD_EDITOR=vim
else
    export EDITOR=vi
    export VISUAL=vi
    export SYSTEMD_EDITOR=vi
fi
export PATH
unset -f add_to_path

# Colors and ls/grep aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# Navigation aliases
alias ll="ls -alF"
alias la="ls -A"
alias l="ls -CF"

# Bash completion
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

# Custom aliases
alias cppcheckk="cppcheck --enable=all --suppress=missingIncludeSystem"
alias valgrindd="valgrind --tool=memcheck --leak-check=yes"

# Translator helpers (translate-shell)
tren() {
    trans en:ru "$*"
}
trens() {
    trans en:ru -speak "$*"
}
trru() {
    trans ru:en "$*"
}
trenb() {
    trans en:ru -b "$*"
}
trrub() {
    trans ru:en -b "$*"
}

# Argos Translate (local)
enru() { printf '%s' "$*" | curl -s -X POST "http://127.0.0.1:5055/?from=en&to=ru" --data-binary @-; echo; }
ruen() { printf '%s' "$*" | curl -s -X POST "http://127.0.0.1:5055/?from=ru&to=en" --data-binary @-; echo; }

# Local LLM translator (ramalama + qwen2.5)
alias tr-start="ramalama serve -p 1234 -d --name aitranslator -c 1024 --temp 0.1 ollama://qwen2.5:1.5b"
alias tr-stop="ramalama stop aitranslator"
_aitr() {
  local dir="$1" ex_in="$2" ex_out="$3"
  shift 3
  curl -s http://127.0.0.1:1234/v1/chat/completions \
    -H "Content-Type: application/json" \
    -d "$(jq -n --arg dir "$dir" --arg ein "$ex_in" --arg eout "$ex_out" --arg txt "$*" '{
      model: "qwen2.5:1.5b",
      temperature: 0.1,
      messages: [
        {role: "system", content: ("You are a strict translator. Translate the text into " + $dir + ". Output ONLY the translation.")},
        {role: "user", content: ("Translate to " + $dir + ": " + $ein)},
        {role: "assistant", content: $eout},
        {role: "user", content: ("Translate to " + $dir + ": " + $txt)}
      ]
    }')" | jq -r '.choices[0].message.content'
}
aien() { _aitr "Russian" "good morning" "доброе утро" "$*"; }
airu() { _aitr "English" "доброе утро" "good morning" "$*"; }

# Load modular configs from ~/.bashrc.d
if [ -d "$HOME/.bashrc.d" ]; then
    for rc in "$HOME/.bashrc.d/"*; do
        if [ -f "$rc" ] && [ -r "$rc" ]; then
            . "$rc"
        fi
    done
    unset rc
fi

# Two-line prompt with exit code, container badge, and Git branch
__set_bash_prompt() {
    local EXIT_CODE="$?"

    # Wrap ANSI colors in \[ \] to preserve line-wrapping calculation
    local C_RESET="\[\033[00m\]"
    local C_USER="\[\033[01;32m\]"
    local C_HOST="\[\033[01;32m\]"
    local C_PATH="\[\033[01;34m\]"
    local C_GIT="\[\033[01;33m\]"
    local C_BOX="\[\033[01;35m\]"
    local C_ERR="\[\033[01;31m\]"
    local C_PROMPT="\[\033[01;35m\]"

    # Highlight root username in red
    if [ "$EUID" -eq 0 ]; then
        C_USER="\[\033[01;31m\]"
    fi

    # Previous command exit code
    local STATUS_BADGE=""
    if [ $EXIT_CODE -ne 0 ]; then
        STATUS_BADGE="${C_ERR}[${EXIT_CODE}] ${C_RESET}"
    fi

    # Detect Distrobox / container environment
    local CONTAINER_NAME="${CONTAINER_ID:-}"
    if [ -z "$CONTAINER_NAME" ] && [ -r /run/.containerenv ]; then
        local line
        while IFS= read -r line || [ -n "$line" ]; do
            if [[ "$line" == name=* ]]; then
                CONTAINER_NAME="${line#name=}"
                CONTAINER_NAME="${CONTAINER_NAME//\"/}"
                break
            fi
        done < /run/.containerenv
    elif [ -z "$CONTAINER_NAME" ] && [ -f /.dockerenv ]; then
        CONTAINER_NAME="docker"
    fi

    local BOX_BADGE=""
    if [ -n "$CONTAINER_NAME" ]; then
        BOX_BADGE="${C_BOX}[box:${CONTAINER_NAME}]${C_RESET} "
    fi

    # Git branch, tag, or commit hash
    local GIT_BRANCH=""
    local REF
    REF=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
    if [ "$REF" = "HEAD" ]; then
        REF=$(git describe --tags --always 2>/dev/null)
    fi
    if [ -n "$REF" ]; then
        GIT_BRANCH=" ${C_GIT}(${REF})${C_RESET}"
    fi

    PS1="${STATUS_BADGE}${BOX_BADGE}${C_USER}\u${C_RESET}@${C_HOST}\h${C_RESET}:${C_PATH}\w${C_RESET}${GIT_BRANCH}\n${C_PROMPT}\$${C_RESET} "
}

PROMPT_COMMAND=__set_bash_prompt
unset -f command_not_found_handle
