#!/bin/sh

set -eu

ARCH=$(uname -m)
VERSION=$(cat ~/version)
export ARCH VERSION
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/scalable/apps/page.codeberg.libre_menu_editor.LibreMenuEditor.svg
export DESKTOP=/usr/share/applications/page.codeberg.libre_menu_editor.LibreMenuEditor.desktop
export DEPLOY_PYTHON=1
export DEPLOY_GTK=1
export GTK_DIR=gtk-4.0
export DEPLOY_LOCALE=1
export STARTUPWMCLASS=page.codeberg.libre_menu_editor.LibreMenuEditor # Default to Wayland's wmclass. For X11, GTK_CLASS_FIX will force the wmclass to be the Wayland one.
export GTK_CLASS_FIX=1

# Deploy dependencies
quick-sharun /usr/bin/libre-menu-editor \
             /usr/bin/xdg-open \
             /usr/lib/libgirepository*.so* \
             /usr/share/libre-menu-editor

# Ensure the interpreter shebang and executable bit survive deployment so the
# bundled Python is used regardless of the host
sed -i -e '1s|^#!/usr/bin/python3$|#!/usr/bin/env python3|' \
       -e '1s|^#!/usr/bin/env python$|#!/usr/bin/env python3|' \
       ./AppDir/share/libre-menu-editor/main.py
chmod +x ./AppDir/share/libre-menu-editor/main.py

# Sanity checks
test -x ./AppDir/bin/libre-menu-editor
test -f ./AppDir/bin/xdg-open
test -f ./AppDir/share/libre-menu-editor/modules/gui.py
[ "$(head -n 1 ./AppDir/share/libre-menu-editor/main.py)" = '#!/usr/bin/env python3' ]

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Test the final app
quick-sharun --test ./dist/*.AppImage
