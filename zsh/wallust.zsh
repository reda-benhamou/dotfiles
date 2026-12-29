# Dynamic Zsh syntax highlighting
typeset -gA ZSH_HIGHLIGHT_STYLES

update_zsh_colors() {
  local config="$1"
  local accent secondary muted
  local key value

  [[ -r "$config" ]] || return

  # Read colors from generated Starship theme
  while IFS='=' read -r key value; do
    key=${key// /}
    value=${value// /}
    value=${value//\"/}

    case "$key" in
      accent)    accent="$value" ;;
      secondary) secondary="$value" ;;
      muted)     muted="$value" ;;
    esac
  done < "$config"

  [[ -n "$accent" && -n "$secondary" && -n "$muted" ]] || return

  # Commands
  ZSH_HIGHLIGHT_STYLES[command]="fg=$accent,bold"
  ZSH_HIGHLIGHT_STYLES[builtin]="fg=$accent,bold"
  ZSH_HIGHLIGHT_STYLES[alias]="fg=$accent,bold"
  ZSH_HIGHLIGHT_STYLES[function]="fg=$accent,bold"

  # Invalid commands
  ZSH_HIGHLIGHT_STYLES[unknown-token]="fg=#f7768e,bold"

  # Directories and paths
  ZSH_HIGHLIGHT_STYLES[path]="fg=$secondary,underline"
  ZSH_HIGHLIGHT_STYLES[path_prefix]="fg=$secondary"

  # Quoted strings
  ZSH_HIGHLIGHT_STYLES[single-quoted-argument]="fg=$secondary"
  ZSH_HIGHLIGHT_STYLES[double-quoted-argument]="fg=$secondary"

  # Command options
  ZSH_HIGHLIGHT_STYLES[single-hyphen-option]="fg=$secondary"
  ZSH_HIGHLIGHT_STYLES[double-hyphen-option]="fg=$secondary"

  # Operators
  ZSH_HIGHLIGHT_STYLES[commandseparator]="fg=$accent,bold"
  ZSH_HIGHLIGHT_STYLES[redirection]="fg=$accent"

  # Comments
  ZSH_HIGHLIGHT_STYLES[comment]="fg=$muted"

  # Autosuggestions
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=$muted"
}

# Dynamic Starship theme
typeset -g STARSHIP_WINDOW_ADDRESS
typeset -g STARSHIP_MONITOR

# Remember this terminal's window address
STARSHIP_WINDOW_ADDRESS=$(
  hyprctl activewindow -j | jq -r '.address // empty'
)

# Detect this terminal's monitor
update_starship_theme() {
  local monitor_id monitor config

  monitor_id=$(hyprctl clients -j | jq -r \
    --arg addr "$STARSHIP_WINDOW_ADDRESS" \
    '.[] | select(.address == $addr) | .monitor')

  [[ -z "$monitor_id" ]] && return 0

  monitor=$(hyprctl monitors -j | jq -r \
    --argjson id "$monitor_id" \
    '.[] | select(.id == $id) | .name')

  config="$HOME/.cache/starship-wallust/$monitor.toml"

  if [[ -f "$config" ]]; then
    export STARSHIP_CONFIG="$config"
    STARSHIP_MONITOR="$monitor"

    update_zsh_colors "$config"
  fi
  return 0
}

# Initialize theme
update_starship_theme

# Initialize Starship
eval "$(starship init zsh)"

# Refresh before each prompt
autoload -Uz add-zsh-hook
add-zsh-hook precmd update_starship_theme

# Listen to Hyprland events
zmodload zsh/net/socket

_wallust_event() {
  local event
  local fd="$1"

  if ! IFS= read -r -u "$fd" event; then
    zle -F "$fd"
    exec {fd}<&-
    return
  fi

  case "$event" in
    movewindow\>\>*|movewindowv2\>\>*|moveworkspace\>\>*|focusedmon\>\>*)
      local previous="$STARSHIP_MONITOR"

      update_starship_theme

      if [[ "$previous" != "$STARSHIP_MONITOR" ]]; then
        zle reset-prompt
        zle -R
      fi
      ;;
  esac
}

# Connect to Hyprland IPC socket
_wallust_socket="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

if [[ -S "$_wallust_socket" ]]; then
  if zsocket "$_wallust_socket"; then
    typeset -g WALLUST_FD="$REPLY"
    zle -N _wallust_event
    zle -F -w "$WALLUST_FD" _wallust_event
  fi
fi
