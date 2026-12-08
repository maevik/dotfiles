export ZSH="$HOME/.oh-my-zsh"
export ZSH_COMPDUMP="$HOME/.cache/zsh/zcompdump-$HOST"

ZSH_THEME=""

plugins=(git)

source $ZSH/oh-my-zsh.sh

ZSH_THEME_GIT_PROMPT_PREFIX=":%F{yellow}"
ZSH_THEME_GIT_PROMPT_SUFFIX="%f"
ZSH_THEME_GIT_PROMPT_DIRTY=""
ZSH_THEME_GIT_PROMPT_CLEAN=""

alias emacs="emacs -nw --no-site-file"

PROMPT='%B%F{green}%n%b%f%B%F{white}@%b%f%F{117}%m%f:%B%F{blue}%~%b%f$(git_prompt_info)%(?. -. %F{red}%?%f)%F{green}$%f '
