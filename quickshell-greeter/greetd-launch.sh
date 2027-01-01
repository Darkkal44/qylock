#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYSTEM_CONFIG_DIR="/etc/qylock-greeter"
PREVIEW=0
THEME_ARG=""

for arg in "$@"; do
    case "$arg" in
        --preview|-p)
            PREVIEW=1
            ;;
        --help|-h)
            echo "Usage: $(basename "$0") [--preview] [theme-name]"
            exit 0
            ;;
        *)
            THEME_ARG="$arg"
            ;;
    esac
done

# Use local imports when installed, or fall back to repo's quickshell-lockscreen/imports.
if [ -d "$DIR/imports" ]; then
    IMPORT_DIR="$DIR/imports"
elif [ -d "$DIR/../quickshell-lockscreen/imports" ]; then
    IMPORT_DIR="$DIR/../quickshell-lockscreen/imports"
else
    echo "ERROR: Could not find QML imports directory." >&2
    exit 1
fi

export QML2_IMPORT_PATH="$IMPORT_DIR${QML2_IMPORT_PATH:+:$QML2_IMPORT_PATH}"
export QML_XHR_ALLOW_FILE_READ=1
export XDG_SESSION_TYPE="${XDG_SESSION_TYPE:-wayland}"

if [ "$PREVIEW" -eq 1 ]; then
    export QS_TESTING=1
fi

# Resolve theme: CLI arg -> env -> /etc/qylock-greeter/theme -> $DIR/theme -> default.
if [ -n "$THEME_ARG" ]; then
    export QS_THEME="$THEME_ARG"
elif [ -n "${QS_THEME:-}" ]; then
    export QS_THEME
elif [ -r "$SYSTEM_CONFIG_DIR/theme" ]; then
    export QS_THEME="$(tr -d '[:space:]' < "$SYSTEM_CONFIG_DIR/theme")"
elif [ -r "$DIR/theme" ]; then
    export QS_THEME="$(tr -d '[:space:]' < "$DIR/theme")"
else
    export QS_THEME="nier-automata"
fi

# Resolve theme directory (installed layout vs repo checkout layout).
if [ -d "$DIR/themes/$QS_THEME" ]; then
    export QS_THEME_PATH="$DIR/themes/$QS_THEME"
elif [ -d "$DIR/../themes/$QS_THEME" ]; then
    export QS_THEME_PATH="$DIR/../themes/$QS_THEME"
else
    echo "ERROR: Theme '$QS_THEME' not found under $DIR/themes or $DIR/../themes." >&2
    exit 1
fi

# Optional defaults configured by greetd.sh.
if [ -z "${QS_DEFAULT_SESSION:-}" ] && [ -r "$SYSTEM_CONFIG_DIR/default-session" ]; then
    export QS_DEFAULT_SESSION="$(tr -d '\r\n' < "$SYSTEM_CONFIG_DIR/default-session")"
fi

if [ -z "${QS_DEFAULT_USER:-}" ] && [ -r "$SYSTEM_CONFIG_DIR/default-user" ]; then
    export QS_DEFAULT_USER="$(tr -d '\r\n' < "$SYSTEM_CONFIG_DIR/default-user")"
fi

echo "Starting qylock greetd greeter with theme: $QS_THEME"
echo "Theme path: $QS_THEME_PATH"

exec quickshell -p "$DIR/greeter_shell.qml"
