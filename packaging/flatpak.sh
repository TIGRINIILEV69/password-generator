#!/bin/sh
# Requires the org.kde.Sdk and org.kde.Platform 6.11 runtimes from Flathub.
set -eu
cd "$(dirname "$0")/.."
id=io.github.TIGRINIILEV69.Vanguard
mkdir -p build dist
work=$(mktemp -d "$PWD/build/flatpak.XXXXXX")
trap 'rm -rf "$work"' EXIT
app="$work/app"
mkdir "$work/source"
cp -R src ui tests assets resources.qrc vanguard.pro Makefile "$work/source/"
flatpak build-init "$app" "$id" org.kde.Sdk org.kde.Platform 6.11
flatpak build --bind-mount="/run/build/vanguard=$work/source" --build-dir=/run/build/vanguard \
    "$app" sh -ec 'make -j4 QMAKE=qmake all test && install -Dm755 build/vanguard /app/bin/vanguard'
install -Dm644 LICENSE "$app/files/share/licenses/$id/LICENSE"
install -Dm644 assets/icon.svg "$app/files/share/icons/hicolor/scalable/apps/$id.svg"
mkdir -p "$app/files/share/applications"
sed "s/^Icon=.*/Icon=$id/" assets/vanguard.desktop > "$app/files/share/applications/$id.desktop"
flatpak build-finish --command=vanguard --share=ipc --socket=wayland --socket=fallback-x11 \
    --device=dri --talk-name=org.kde.StatusNotifierWatcher "$app"
flatpak build-export "$work/repo" "$app"
flatpak build-bundle --runtime-repo=https://flathub.org/repo/flathub.flatpakrepo \
    "$work/repo" "dist/Vanguard-$(flatpak --default-arch).flatpak" "$id"
