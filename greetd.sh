#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GREETER_SRC="$DIR/quickshell-greeter"
IMPORTS_SRC="$DIR/quickshell-lockscreen/imports"
THEMES_SRC="$DIR/themes"

INSTALL_DIR="/usr/share/qylock-greeter"
CONFIG_DIR="/etc/qylock-greeter"
BIN_LINK="/usr/local/bin/qylock-greeter"
GREETD_CONFIG="/etc/greetd/config.toml"

DRY_RUN=0

# Reset Colors
trap 'echo -ne "\033[0m"' EXIT

# UI Palette (matches quickshell.sh)
C_MAIN='\033[38;2;202;169;224m'
C_ACCENT='\033[38;2;145;177;240m'
C_DIM='\033[38;2;129;122;150m'
C_GREEN='\033[38;2;166;209;137m'
C_YELLOW='\033[38;2;229;200;144m'
C_RED='\033[38;2;231;130;132m'
C_BOLD='\033[1m'
C_RESET='\033[0m'

header() {
    echo -e "${C_MAIN}${C_BOLD}"
    echo " ╭──────────────────────────────────────────╮"
    echo " │       🔑 GREETD / QUICKSHELL SETUP 🔑    │"
    echo " ╰──────────────────────────────────────────╯"
    echo -e "${C_RESET}"
}

info()    { echo -e "${C_MAIN}${C_BOLD} ╭─ 󰓅 $1${C_RESET}"; }
substep() { echo -e "${C_MAIN}${C_BOLD} │  ${C_DIM}❯ ${C_RESET}$1"; }
success() { echo -e "${C_MAIN}${C_BOLD} ╰─ ${C_GREEN}✔ ${C_RESET}$1\n"; }
warn()    { echo -e "${C_YELLOW}${C_BOLD} │   ${C_RESET}$1"; }
error()   { echo -e "${C_MAIN}${C_BOLD} ╰─ ${C_RED}✘ ${C_RESET}$1\n"; }

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTION]

Options:
  --preview [theme]   Preview a theme safely in a window (no sudo, no system changes)
  --dry-run           Walk through setup and print commands without modifying the system
  --print-steps       Print manual installation steps and exit
  --help, -h          Show this help message
EOF
}

print_manual_steps() {
    cat <<'EOF'
Manual greetd setup for qylock (Quickshell greeter)
===================================================

1. Ensure dependencies are installed:
   - Core:      greetd, quickshell, qt6-declarative, qt6-5compat, qt6-svg
   - Video:     qt6-multimedia, qt6-multimedia-ffmpeg, gst-plugins-{base,good,bad,ugly}
   - Host WM:   cage (recommended, lightweight) OR your existing hyprland

2. Copy files to a world-readable directory (the `greeter` user cannot read /home/$USER):
   sudo mkdir -p /usr/share/qylock-greeter/themes /etc/qylock-greeter
   sudo cp -r quickshell-greeter/* /usr/share/qylock-greeter/
   sudo cp -r quickshell-lockscreen/imports /usr/share/qylock-greeter/imports
   # Copy either one theme (recommended; all themes total ~588 MB):
   sudo cp -r themes/<theme-name> /usr/share/qylock-greeter/themes/
   # (Or copy everything: sudo cp -r themes/* /usr/share/qylock-greeter/themes/)
   sudo chmod -R a+rX /usr/share/qylock-greeter
   sudo chmod a+rx /usr/share/qylock-greeter/greetd-launch.sh
   sudo ln -sfn /usr/share/qylock-greeter/greetd-launch.sh /usr/local/bin/qylock-greeter

3. Set the active theme (and optional default session/user):
   echo "<theme-name>" | sudo tee /etc/qylock-greeter/theme
   # Optional:
   echo "hyprland.desktop" | sudo tee /etc/qylock-greeter/default-session
   echo "<your-username>"  | sudo tee /etc/qylock-greeter/default-user

4. Back up and edit /etc/greetd/config.toml:
   sudo cp /etc/greetd/config.toml /etc/greetd/config.toml.bak

   With cage (recommended):
     [terminal]
     vt = 1

     [default_session]
     command = "cage -s -- /usr/local/bin/qylock-greeter"
     user = "greeter"

   With Hyprland 0.57+ (no extra compositor needed):
     [terminal]
     vt = 1

     [default_session]
     command = "Hyprland -c /usr/share/qylock-greeter/hyprland-greeter.lua"
     user = "greeter"

5. Verify & enable greetd (only after confirming no other DM conflicts):
   # Test Hyprland config syntax if using Hyprland:
   hyprland --verify-config -c /usr/share/qylock-greeter/hyprland-greeter.lua
   # Disable your current display manager (e.g. sddm) if active, then:
   sudo systemctl enable greetd.service
   # Keep Ctrl+Alt+F2 ready in case you need a TTY to revert /etc/greetd/config.toml.
EOF
}

run_cmd() {
    if [ "$DRY_RUN" -eq 1 ]; then
        echo -e " ${C_DIM}[dry-run]${C_RESET} $*"
    else
        "$@"
    fi
}

# Handle CLI flags before interactive flow
if [ "${1:-}" = "--help" ] || [ "${1:-}" = "-h" ]; then
    usage
    exit 0
elif [ "${1:-}" = "--print-steps" ]; then
    print_manual_steps
    exit 0
elif [ "${1:-}" = "--preview" ]; then
    shift || true
    exec "$GREETER_SRC/greetd-launch.sh" --preview "${1:-}"
elif [ "${1:-}" = "--dry-run" ]; then
    DRY_RUN=1
elif [ -n "${1:-}" ]; then
    echo "Unknown option: $1" >&2
    usage >&2
    exit 1
fi

header

if [ "$DRY_RUN" -eq 1 ]; then
    info "DRY RUN MODE ENABLED"
    success "No system files or packages will be modified."
fi

# 1. Dependency checks
info "Checking dependencies..."

if [ ! -d "$GREETER_SRC" ] || [ ! -d "$IMPORTS_SRC" ] || [ ! -d "$THEMES_SRC" ]; then
    error "Missing required repo directories (quickshell-greeter, quickshell-lockscreen/imports, or themes)."
    exit 1
fi

MISSING_DEPS=0
if command -v greetd >/dev/null 2>&1; then
    substep "greetd found"
else
    warn "greetd is not installed"
    MISSING_DEPS=1
fi

if command -v quickshell >/dev/null 2>&1; then
    substep "quickshell found ($(quickshell --version 2>/dev/null | head -n1 || echo 'unknown version'))"
else
    warn "quickshell is not installed"
    MISSING_DEPS=1
fi

if [ "$MISSING_DEPS" -eq 1 ] && [ "$DRY_RUN" -eq 0 ]; then
    error "Install missing core dependencies before running setup."
    exit 1
fi

# Detect available Wayland compositors for hosting the greeter
AVAILABLE_COMPOSITOR=()
for wm in cage hyprland sway labwc; do
    if command -v "$wm" >/dev/null 2>&1; then
        AVAILABLE_COMPOSITOR+=("$wm")
    fi
done

if [ "${#AVAILABLE_COMPOSITOR[@]}" -eq 0 ]; then
    warn "No Wayland compositor found (install cage, hyprland, sway, or labwc)"
    if [ "$DRY_RUN" -eq 0 ]; then
        error "A minimal Wayland compositor is required to host Quickshell under greetd."
        exit 1
    fi
else
    substep "Available compositors: ${AVAILABLE_COMPOSITOR[*]}"
fi

success "Dependency check finished"

# 2. Compositor selection
info "Select Wayland compositor to host greetd greeter..."
echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}1 ${C_DIM}❯ ${C_RESET}cage -s -- $BIN_LINK ${C_DIM}(lightweight kiosk; requires cage)${C_RESET}"
echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}2 ${C_DIM}❯ ${C_RESET}Hyprland -c $INSTALL_DIR/hyprland-greeter.lua ${C_DIM}(uses installed hyprland 0.57+ Lua config)${C_RESET}"
echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}3 ${C_DIM}❯ ${C_RESET}sway -c $INSTALL_DIR/sway-greeter.conf ${C_DIM}(requires sway)${C_RESET}"
echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}4 ${C_DIM}❯ ${C_RESET}labwc -S $BIN_LINK ${C_DIM}(requires labwc)${C_RESET}"

DEFAULT_COMP=1
if ! command -v cage >/dev/null 2>&1 && command -v hyprland >/dev/null 2>&1; then
    DEFAULT_COMP=2
fi

echo -ne "${C_MAIN}${C_BOLD} ╰─ ${C_YELLOW}Choice [1-4, default ${DEFAULT_COMP}]: ${C_RESET}"
read -rp "" COMP_CHOICE
COMP_CHOICE="${COMP_CHOICE:-$DEFAULT_COMP}"

GREETD_COMMAND=""
COMP_NAME=""
case "$COMP_CHOICE" in
    1)
        COMP_NAME="cage"
        GREETD_COMMAND="cage -s -- $BIN_LINK"
        ;;
    2)
        COMP_NAME="hyprland"
        GREETD_COMMAND="Hyprland -c $INSTALL_DIR/hyprland-greeter.lua"
        ;;
    3)
        COMP_NAME="sway"
        GREETD_COMMAND="sway -c $INSTALL_DIR/sway-greeter.conf"
        ;;
    4)
        COMP_NAME="labwc"
        GREETD_COMMAND="labwc -S $BIN_LINK"
        ;;
    *)
        COMP_NAME="hyprland"
        GREETD_COMMAND="Hyprland -c $INSTALL_DIR/hyprland-greeter.lua"
        substep "Invalid choice, defaulting to Hyprland."
        ;;
esac

if ! command -v "$COMP_NAME" >/dev/null 2>&1; then
    warn "$COMP_NAME is not currently installed — remember to install it before rebooting."
fi
success "Selected compositor: ${C_ACCENT}$COMP_NAME${C_RESET}"

# 3. Theme selection
info "Selecting Greetd Theme..."

mapfile -t THEMES < <(find "$THEMES_SRC" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)
if command -v fzf >/dev/null 2>&1 && [ -t 0 ] && [ -t 1 ]; then
    THEME_NAME="$(printf '%s\n' "${THEMES[@]}" | fzf --prompt="Select theme: " --height=15 --reverse --border --header="Select greetd greeter theme" || true)"
    THEME_NAME="${THEME_NAME:-nier-automata}"
else
    for i in "${!THEMES[@]}"; do
        echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}$((i+1)) ${C_DIM}❯ ${C_RESET}${THEMES[$i]}"
    done
    echo -ne "${C_MAIN}${C_BOLD} ╰─ ${C_YELLOW}Choice: ${C_RESET}"
    read -rp "" SELECTION
    if [[ "$SELECTION" =~ ^[0-9]+$ ]] && [ "$SELECTION" -ge 1 ] && [ "$SELECTION" -le "${#THEMES[@]}" ]; then
        THEME_NAME="${THEMES[$((SELECTION-1))]}"
    else
        THEME_NAME="nier-automata"
        substep "Invalid selection, defaulting to '$THEME_NAME'."
    fi
fi

# Collect per-theme sed tweaks to apply to the installed copy (keeps repo clean).
THEME_TWEAKS=()
THEME_BASE="$THEME_NAME"

if [ "$THEME_NAME" = "terraria" ]; then
    info "Customizing Terraria sub-theme..."
    echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}1 ${C_DIM}❯ ${C_RESET}Time-based (Transitions with day/night)"
    echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}2 ${C_DIM}❯ ${C_RESET}Random (New background per boot)"
    echo -ne "${C_MAIN}${C_BOLD} ╰─ ${C_YELLOW}Choice [1/2]: ${C_RESET}"
    read -rp "" SUB_OPT
    case "$SUB_OPT" in
        1) THEME_TWEAKS+=("s/^background_mode=.*/background_mode=time/") ;;
        2) THEME_TWEAKS+=("s/^background_mode=.*/background_mode=random/") ;;
    esac
fi

if [ "$THEME_NAME" = "Genshin" ]; then
    info "Customizing Genshin Impact sub-theme..."
    echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}1 ${C_DIM}❯ ${C_RESET}Time-based (Dawn / Day / Dusk / Night)"
    echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}2 ${C_DIM}❯ ${C_RESET}Random (New background per boot)"
    echo -ne "${C_MAIN}${C_BOLD} ╰─ ${C_YELLOW}Choice [1/2]: ${C_RESET}"
    read -rp "" SUB_OPT
    case "$SUB_OPT" in
        1) THEME_TWEAKS+=("s/^background_mode=.*/background_mode=time/") ;;
        2) THEME_TWEAKS+=("s/^background_mode=.*/background_mode=random/") ;;
    esac
fi

if [ "$THEME_NAME" = "clockwork" ]; then
    info "Clockwork — Select a clock variant..."
    echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}1 ${C_DIM}❯ ${C_RESET}Orbital"
    echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}2 ${C_DIM}❯ ${C_RESET}Tape"
    echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}3 ${C_DIM}❯ ${C_RESET}Neo-Brutalism"
    echo -ne "${C_MAIN}${C_BOLD} ╰─ ${C_YELLOW}Choice [1-3]: ${C_RESET}"
    read -rp "" CW_VARIANT
    case "$CW_VARIANT" in
        1) CW_SUBDIR="orbital" ;;
        2) CW_SUBDIR="tape" ;;
        3) CW_SUBDIR="neo-orbital" ;;
        *) CW_SUBDIR="orbital"; substep "Invalid choice, defaulting to Orbital." ;;
    esac
    THEME_NAME="clockwork/$CW_SUBDIR"

    if [ "$CW_SUBDIR" = "orbital" ]; then
        echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}1 ${C_DIM}❯ ${C_RESET}Dark Mode (Default)"
        echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}2 ${C_DIM}❯ ${C_RESET}Light Mode"
        echo -ne "${C_MAIN}${C_BOLD} ╰─ ${C_YELLOW}Choice [1/2]: ${C_RESET}"
        read -rp "" MODE_S
        if [ "$MODE_S" = "2" ]; then
            THEME_TWEAKS+=("s/^themeMode=.*/themeMode=light/")
        else
            THEME_TWEAKS+=("s/^themeMode=.*/themeMode=dark/")
        fi

        echo -ne "${C_MAIN}${C_BOLD} │  ${C_YELLOW}Enable windup animation? (y/n): ${C_RESET}"
        read -rp "" WIND_S
        if [[ "$WIND_S" =~ ^[Nn]$ ]]; then
            THEME_TWEAKS+=("s/^enableWindup=.*/enableWindup=false/")
        else
            THEME_TWEAKS+=("s/^enableWindup=.*/enableWindup=true/")
        fi
    elif [ "$CW_SUBDIR" = "neo-orbital" ]; then
        echo -ne "${C_MAIN}${C_BOLD} │  ${C_YELLOW}Enable windup animation? (y/n): ${C_RESET}"
        read -rp "" WIND_S
        if [[ "$WIND_S" =~ ^[Nn]$ ]]; then
            THEME_TWEAKS+=("s/^enableWindup=.*/enableWindup=false/")
        else
            THEME_TWEAKS+=("s/^enableWindup=.*/enableWindup=true/")
        fi
    fi
fi

if [ "$THEME_NAME" = "osu" ] || [ "$THEME_NAME" = "osumania" ]; then
    info "Customizing $THEME_NAME theme..."
    echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}1 ${C_DIM}❯ ${C_RESET}Main menu only"
    echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}2 ${C_DIM}❯ ${C_RESET}Main menu + rhythm game gate"
    echo -ne "${C_MAIN}${C_BOLD} ╰─ ${C_YELLOW}Choice [1/2]: ${C_RESET}"
    read -rp "" OSU_OPT
    if [ "$OSU_OPT" = "1" ]; then
        THEME_TWEAKS+=("s/^gameMode=.*/gameMode=menu/")
    else
        THEME_TWEAKS+=("s/^gameMode=.*/gameMode=game/")
    fi
fi

success "Selected theme: ${C_ACCENT}$THEME_NAME${C_RESET}"

# 4. Install scope (single theme vs all themes)
info "Select theme copy scope..."
echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}1 ${C_DIM}❯ ${C_RESET}Selected theme only (${THEME_NAME}) ${C_DIM}[recommended, saves space]${C_RESET}"
echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}2 ${C_DIM}❯ ${C_RESET}All themes ${C_DIM}(~588 MB, allows instant switching via $CONFIG_DIR/theme)${C_RESET}"
echo -ne "${C_MAIN}${C_BOLD} ╰─ ${C_YELLOW}Choice [1/2, default 1]: ${C_RESET}"
read -rp "" SCOPE_CHOICE
SCOPE_CHOICE="${SCOPE_CHOICE:-1}"
success "Copy scope selected"

# 5. Optional default session
DEFAULT_SESSION=""
mapfile -t SESSION_FILES < <(
    for d in /usr/share/wayland-sessions /usr/share/xsessions; do
        [ -d "$d" ] || continue
        for f in "$d"/*.desktop; do
            [ -f "$f" ] && basename "$f"
        done
    done | sort -u
)

if [ "${#SESSION_FILES[@]}" -gt 0 ]; then
    info "Optional default session..."
    echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}0 ${C_DIM}❯ ${C_RESET}(Auto / first detected session)"
    for i in "${!SESSION_FILES[@]}"; do
        echo -e "${C_MAIN}${C_BOLD} │  ${C_ACCENT}$((i+1)) ${C_DIM}❯ ${C_RESET}${SESSION_FILES[$i]}"
    done
    echo -ne "${C_MAIN}${C_BOLD} ╰─ ${C_YELLOW}Choice [default 0]: ${C_RESET}"
    read -rp "" S_CHOICE
    if [[ "$S_CHOICE" =~ ^[0-9]+$ ]] && [ "$S_CHOICE" -ge 1 ] && [ "$S_CHOICE" -le "${#SESSION_FILES[@]}" ]; then
        DEFAULT_SESSION="${SESSION_FILES[$((S_CHOICE-1))]}"
    fi
    success "Default session: ${DEFAULT_SESSION:-auto}"
fi

# 6. Font check
FONT_COUNT=$(find "$THEMES_SRC/$THEME_NAME/font" -maxdepth 1 \( -name "*.ttf" -o -name "*.otf" \) 2>/dev/null | wc -l || true)
if [ "$FONT_COUNT" -eq 0 ]; then
    echo -e "${C_YELLOW}${C_BOLD} ╭─   MISSING FONT NOTE${C_RESET}"
    echo -e "${C_YELLOW}${C_BOLD} │${C_RESET}  ${C_DIM}No .ttf/.otf found in $THEMES_SRC/$THEME_NAME/font/${C_RESET}"
    echo -e "${C_YELLOW}${C_BOLD} ╰─ ${C_DIM}Check README.md if this theme requires a custom font.${C_RESET}\n"
fi

# Preserve existing VT if present in /etc/greetd/config.toml
VT_LINE="vt = 1"
if [ -r "$GREETD_CONFIG" ]; then
    EXISTING_VT=$(grep -E '^[[:space:]]*vt[[:space:]]*=' "$GREETD_CONFIG" | head -n1 | xargs || true)
    [ -n "$EXISTING_VT" ] && VT_LINE="$EXISTING_VT"
fi

# 7. Summary & confirmation
info "Planned system changes"
substep "Install greeter files to: $INSTALL_DIR (world-readable for user 'greeter')"
substep "Install launcher symlink:   $BIN_LINK -> $INSTALL_DIR/greetd-launch.sh"
substep "Write active theme config:  $CONFIG_DIR/theme = $THEME_NAME"
[ -n "$DEFAULT_SESSION" ] && substep "Write default session:      $CONFIG_DIR/default-session = $DEFAULT_SESSION"
substep "Back up & update:           $GREETD_CONFIG"
substep "Greetd command:             $GREETD_COMMAND"

if [ "$DRY_RUN" -eq 0 ]; then
    echo -ne "${C_MAIN}${C_BOLD} │  ${C_YELLOW}Proceed with sudo installation? (y/n): ${C_RESET}"
    read -n 1 -r
    echo
    if [[ ! "$REPLY" =~ ^[Yy]$ ]]; then
        error "Installation cancelled — no changes were made."
        exit 0
    fi
fi

# 8. Install files
info "Installing qylock greetd greeter..."
run_cmd sudo mkdir -p "$INSTALL_DIR/themes" "$CONFIG_DIR"
run_cmd sudo cp -r "$GREETER_SRC"/* "$INSTALL_DIR/"
run_cmd sudo rm -rf "$INSTALL_DIR/imports"
run_cmd sudo cp -r "$IMPORTS_SRC" "$INSTALL_DIR/imports"

if [ "$SCOPE_CHOICE" = "2" ]; then
    run_cmd sudo cp -r "$THEMES_SRC"/* "$INSTALL_DIR/themes/"
else
    run_cmd sudo mkdir -p "$INSTALL_DIR/themes/$(dirname "$THEME_NAME")"
    run_cmd sudo rm -rf "$INSTALL_DIR/themes/$THEME_NAME"
    run_cmd sudo cp -r "$THEMES_SRC/$THEME_NAME" "$INSTALL_DIR/themes/$THEME_NAME"
fi

# Apply optional theme.conf tweaks to the installed copy
for expr in "${THEME_TWEAKS[@]}"; do
    CONF_PATH="$INSTALL_DIR/themes/$THEME_NAME/theme.conf"
    if [ -f "$THEMES_SRC/$THEME_NAME/theme.conf" ]; then
        run_cmd sudo sed -i "$expr" "$CONF_PATH"
    fi
done

if [ "$COMP_NAME" = "sway" ]; then
    if [ "$DRY_RUN" -eq 1 ]; then
        echo -e " ${C_DIM}[dry-run]${C_RESET} write $INSTALL_DIR/sway-greeter.conf"
    else
        sudo tee "$INSTALL_DIR/sway-greeter.conf" >/dev/null <<EOF
exec "$BIN_LINK; swaymsg exit"
default_border none
gaps inner 0
gaps outer 0
EOF
    fi
fi

# Ensure world-readable permissions so `greeter` user can load QML & assets
run_cmd sudo chmod -R a+rX "$INSTALL_DIR" "$CONFIG_DIR"
run_cmd sudo chmod a+rx "$INSTALL_DIR/greetd-launch.sh"
run_cmd sudo ln -sfn "$INSTALL_DIR/greetd-launch.sh" "$BIN_LINK"

# Write /etc/qylock-greeter configs
if [ "$DRY_RUN" -eq 1 ]; then
    echo -e " ${C_DIM}[dry-run]${C_RESET} write $CONFIG_DIR/theme -> $THEME_NAME"
    [ -n "$DEFAULT_SESSION" ] && echo -e " ${C_DIM}[dry-run]${C_RESET} write $CONFIG_DIR/default-session -> $DEFAULT_SESSION"
else
    printf '%s\n' "$THEME_NAME" | sudo tee "$CONFIG_DIR/theme" >/dev/null
    sudo chmod a+r "$CONFIG_DIR/theme"
    if [ -n "$DEFAULT_SESSION" ]; then
        printf '%s\n' "$DEFAULT_SESSION" | sudo tee "$CONFIG_DIR/default-session" >/dev/null
        sudo chmod a+r "$CONFIG_DIR/default-session"
    fi
fi

# 9. Backup and update /etc/greetd/config.toml
BACKUP_PATH="${GREETD_CONFIG}.bak.$(date +%Y%m%d-%H%M%S)"
if [ -f "$GREETD_CONFIG" ]; then
    run_cmd sudo cp "$GREETD_CONFIG" "$BACKUP_PATH"
fi

if [ "$DRY_RUN" -eq 1 ]; then
    echo -e " ${C_DIM}[dry-run]${C_RESET} write $GREETD_CONFIG:"
    echo -e "   [terminal]"
    echo -e "   $VT_LINE"
    echo -e "   [default_session]"
    echo -e "   command = \"$GREETD_COMMAND\""
    echo -e "   user = \"greeter\""
else
    sudo tee "$GREETD_CONFIG" >/dev/null <<EOF
[terminal]
# The VT to run the greeter on.
$VT_LINE

[default_session]
command = "$GREETD_COMMAND"
user = "greeter"
EOF
fi

success "Greetd greeter setup complete!"

# 10. Final notes
info "Next steps & notes"
substep "Preview locally (no login changes):  ./greetd.sh --preview $THEME_NAME"
substep "Switch theme later:                  echo <theme> | sudo tee $CONFIG_DIR/theme"
substep "If using a different DM (like SDDM), disable it before running: sudo systemctl enable greetd.service"
substep "Keep Ctrl+Alt+F2 in mind if you need a TTY to restore: sudo cp $BACKUP_PATH $GREETD_CONFIG"
substep "Video themes require qt6-multimedia, qt6-multimedia-ffmpeg, and gst-plugins-{base,good,bad,ugly}."
substep "Power buttons (reboot/poweroff/suspend) may need a polkit rule allowing the 'greeter' user."
success "All done!"
