# Load aliases
if [[ -f ~/.zsh_aliases ]]; then
    source ~/.zsh_aliases
fi

# Keybind
ZVM_VI_INSERT_ESCAPE_BINDKEY="jj"

# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000

setopt SHARE_HISTORY
setopt APPEND_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_FIND_NO_DUPS

# Color
export TERM=xterm-256color
export COLORTERM=truecolor

# Path
if [[ -f ~/.nix-profile/etc/profile.d/hm-session-vars.sh ]]; then
    source ~/.nix-profile/etc/profile.d/hm-session-vars.sh
fi
export PATH="$HOME/.local/bin:$PATH"

eval "$(sheldon source)"

eval "$(starship init zsh)"

eval "$(direnv hook zsh)"


# WSLの場合の設定
# WSL が足す Windows の PATH（/mnt/c など）を外す。
# 9P 越しの検索が遅く、zsh-syntax-highlighting がキー入力ごとに止まるため
if [[ -n $WSL_DISTRO_NAME ]]; then
    path=(${path:#/mnt/[a-z]/*})
fi

