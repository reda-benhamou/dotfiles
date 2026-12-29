# Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME=""

# Plugins
plugins=(git)

# Initialise Oh My Zsh
source "$ZSH/oh-my-zsh.sh"

# Autosuggestions
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

# Dynamic Wallust and Starship integration
if [[ -f "$HOME/.config/zsh/wallust.zsh" ]]; then
    source "$HOME/.config/zsh/wallust.zsh"
else
    eval "$(starship init zsh)"
fi

# Syntax highlighting
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
