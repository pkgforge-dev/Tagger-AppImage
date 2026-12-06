#!/bin/sh

set -eu

ARCH=$(uname -m)
VERSION=$(pacman -Q tagger | awk '{print $2; exit}')
export ARCH VERSION
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/scalable/apps/org.nickvision.tagger.svg
export DESKTOP=/usr/share/applications/org.nickvision.tagger.desktop
export DEPLOY_DOTNET=1
export STARTUPWMCLASS=org.nickvision.tagger # Default to Wayland's wmclass. For X11, GTK_CLASS_FIX will force the wmclass to be the Wayland one.
export GTK_CLASS_FIX=1

# Trace and deploy all files and directories needed for the application (including binaries, libraries and others)
quick-sharun /usr/bin/org.nickvision.tagger \
             /usr/lib/org.nickvision.tagger \
             /usr/share/help/*/tagger

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Test the final app
quick-sharun --simple-test ./dist/*.AppImage
