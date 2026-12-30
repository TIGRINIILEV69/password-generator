#!/bin/sh
# Install the packaged app for this user only.
set -eu
cd "$(dirname "$0")"
bin="$HOME/.local/bin"
data="${XDG_DATA_HOME:-$HOME/.local/share}"
mkdir -p "$bin"
# Replace an open executable without interrupting the current session.
staged=$(mktemp "$bin/.vanguard.XXXXXX")
trap 'rm -f "$staged"' EXIT
install -m 755 vanguard "$staged"
mv -f "$staged" "$bin/vanguard"
install -Dm644 icon.svg "$data/icons/hicolor/scalable/apps/vanguard.svg"
mkdir -p "$data/applications"
# The desktop session may not include ~/.local/bin in PATH.
while IFS= read -r line; do
    case "$line" in
        Exec=*) printf 'Exec="%s/vanguard"\n' "$bin" ;;
        *) printf '%s\n' "$line" ;;
    esac
done < vanguard.desktop > "$data/applications/vanguard.desktop"
printf 'Installed Vanguard in %s\n' "$bin"
desktop=$(xdg-user-dir DESKTOP 2>/dev/null || printf '%s/Desktop' "$HOME")
if [ -n "$desktop" ] && [ "$desktop" != "$HOME" ]; then
    install -Dm755 "$data/applications/vanguard.desktop" "$desktop/Vanguard.desktop"
    printf 'Added desktop shortcut in %s\n' "$desktop"
fi
