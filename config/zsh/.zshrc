# Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(git)
source $ZSH/oh-my-zsh.sh

# User-local binaries
export PATH="$HOME/.local/bin:$PATH"

# Git log aliases
alias grit="git for-each-ref --format '%(refname:short)' | grep -E \`git branch --show-current | sed 's/^origin\///g'\`'|main|master' | xargs git log --graph --oneline --pretty=format:'%C(yellow)%h %Cblue%>(12)%ad %Cgreen%<(7)%aN%Cred%d %Creset%s' --date=relative HEAD "
alias gritonly="git log --graph --oneline --pretty=format:'%C(yellow)%h %Cblue%>(12)%ad %Cgreen%<(7)%aN%Cred%d %Creset%s' --date=relative "
alias gritmain="git for-each-ref --format '%(refname:short)' | grep \`git branch --show-current | sed 's/^origin\///g'\` | xargs git log --graph --oneline HEAD main origin/main"
