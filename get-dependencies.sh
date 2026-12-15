#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm \
	dconf              \
	desktop-file-utils \
	git                \
	gtk4               \
	hicolor-icon-theme \
	libadwaita         \
	python             \
	python-gobject     \
	xdg-utils

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

echo "Building Libre Menu Editor from source..."
echo "---------------------------------------------------------------"
git clone https://codeberg.org/libre-menu-editor/libre-menu-editor ./LibreMenuEditor
(
	cd ./LibreMenuEditor

	git fetch --tags origin
	TAG=$(git tag --sort=-v:refname | grep -viE 'rc|alpha|beta|pre' | head -1)
	git checkout "$TAG"
	echo "${TAG#v}" > ~/version

	make install
)

# Upstream installs /usr/bin/libre-menu-editor as a symlink to main.py in
# /usr/share. Replace it with a launcher that resolves the library directory
# relative to SHARUN_DIR, keeping main.py in its own directory so its relative
# imports and data lookups (modules, defaults, locales, icons) still work.
rm -f /usr/bin/libre-menu-editor
cat > /usr/bin/libre-menu-editor <<'EOF'
#!/bin/sh
exec "${SHARUN_DIR:-/usr}/share/libre-menu-editor/main.py" "$@"
EOF
chmod +x /usr/bin/libre-menu-editor /usr/share/libre-menu-editor/main.py
