setopt AUTO_CD
setopt INTERACTIVE_COMMENTS
setopt HIST_FCNTL_LOCK
setopt HIST_IGNORE_ALL_DUPS
setopt SHARE_HISTORY
unsetopt AUTO_REMOVE_SLASH
unsetopt HIST_EXPIRE_DUPS_FIRST
unsetopt EXTENDED_HISTORY

# PATH
if [[ "$(uname -sm)" = "Darwin arm64" ]] then export PATH=/opt/homebrew/bin:$PATH; fi
export PATH=$HOME/.local/bin:$PATH
export PATH=$PNPM_HOME/bin:$PATH
export PATH=$HOME/go/bin:$PATH
export PATH=$HOME/.cargo/bin:$PATH
export PATH=/opt/homebrew/opt/llvm/bin:$PATH
export PATH=/opt/homebrew/opt/file-formula/bin:$PATH
export PATH=$HOME/Desktop/yazi/target/debug:$PATH
export PATH=$HOME/Desktop/yazi/target/release:$PATH

# Autoload
fpath=($ZSHAREDIR/zsh-completions/src $fpath)
zmodload zsh/complist
autoload -U compinit edit-command-line
compinit
zle -N edit-command-line

# Plugins
source $ZSHAREDIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
source $ZSHAREDIR/zsh-autosuggestions/zsh-autosuggestions.zsh
source $ZSHAREDIR/zsh-history-substring-search/zsh-history-substring-search.zsh

if [[ -t 0 ]]; then
	source $ZSHAREDIR/fzf/completion.zsh
	source $ZSHAREDIR/fzf/key-bindings.zsh
fi

# Auto completion
zstyle ":completion:*:*:*:*:*" menu select
zstyle ":completion:*" use-cache yes
zstyle ":completion:*" special-dirs true
zstyle ":completion:*" squeeze-slashes true
zstyle ":completion:*" file-sort change
zstyle ":completion:*" matcher-list "m:{[:lower:][:upper:]}={[:upper:][:lower:]}" "r:|=*" "l:|=* r:|=*"
source $ZDOTDIR/keymap.zsh

# pnpm completion from Homebrew
source /opt/homebrew/share/zsh/site-functions/_pnpm 2>/dev/null

# Initialize tools
source $ZDOTDIR/function.zsh
eval "$(starship init zsh)"
eval "$(zoxide init zsh)"
