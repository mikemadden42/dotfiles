# Path to your oh-my-zsh installation.
export ZSH=$HOME/.oh-my-zsh

# Set name of the theme to load.
# Look in ~/.oh-my-zsh/themes/
# Optionally, if you set this to "random", it'll load a random theme each
# time that oh-my-zsh is loaded.
#ZSH_THEME="robbyrussell"
#ZSH_THEME="clean"
#ZSH_THEME="dst"
#ZSH_THEME="eastwood"
#ZSH_THEME="pygmalion"
#ZSH_THEME="sonicradish"
#ZSH_THEME="garyblessington"
#ZSH_THEME="nox"
ZSH_THEME="fox"

# Make PATH entries unique.
typeset -U path PATH

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to disable bi-weekly auto-update checks.
# DISABLE_AUTO_UPDATE="true"

# Uncomment the following line to change how often to auto-update (in days).
# export UPDATE_ZSH_DAYS=13

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"
ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# The optional three formats: "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load? (plugins can be found in ~/.oh-my-zsh/plugins/*)
# Custom plugins may be added to ~/.oh-my-zsh/custom/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
# plugins=(git)
plugins=(brew git rsync)

source $ZSH/oh-my-zsh.sh

# User configuration

# vi mode
bindkey -v

alias vim='nvim'
alias vi='nvim'
alias view='nvim -R'
alias vimdiff='nvim -d'
export EDITOR='nvim'
export VISUAL='nvim'

# Follow the system light/dark appearance, matching bat and ghostty. Resolved at
# startup only, so toggling appearance applies to new shells. Anything that is
# not macOS-in-light-mode gets the dark variant.
_token_variant=dark
if [[ "$OSTYPE" == darwin* ]] && ! defaults read -g AppleInterfaceStyle &>/dev/null; then
  _token_variant=light
fi
# Terminal.app cannot switch profiles automatically, so match its default profile
# instead of the system appearance. Other profiles keep the system variant.
if [[ "$TERM_PROGRAM" == Apple_Terminal ]]; then
  case "$(defaults read com.apple.Terminal 'Default Window Settings' 2>/dev/null)" in
    token-dark)  _token_variant=dark ;;
    token-light) _token_variant=light ;;
  esac
  export BAT_THEME="token-$_token_variant"
fi

# fzf token theme (appends token colors to FZF_DEFAULT_OPTS)
[ -f "$HOME/.config/fzf/token-$_token_variant.zsh" ] && source "$HOME/.config/fzf/token-$_token_variant.zsh"

# ripgrep token theme
export RIPGREP_CONFIG_PATH="$HOME/.config/ripgrep/token-$_token_variant.ripgreprc"

# delta token theme. Overrides delta.features in ~/.gitconfig, which stays as
# the fallback for processes not started from an interactive shell.
export DELTA_FEATURES="side-by-side token-$_token_variant"

export GOPATH=$HOME/go
[ -f "$HOME/.cargo/env" ] && source "$HOME/.cargo/env"
export PATH="$HOME/bin:$GOPATH/bin:$HOME/.local/bin:$PATH"
# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# ssh
# export SSH_KEY_PATH="~/.ssh/dsa_id"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
#alias vi="nvim"
#alias vim="nvim"
#alias view="nvim -R"
#alias vimdiff="nvim -d"

# token zsh shell colors (ls, completion, selection, syntax-highlight styles)
# Loaded last so oh-my-zsh plugin styles are already in place; inert sections
# are harmless. Uses the variant resolved above.
[ -f "$HOME/.config/zsh/token-$_token_variant.zsh" ] && source "$HOME/.config/zsh/token-$_token_variant.zsh"
unset _token_variant
