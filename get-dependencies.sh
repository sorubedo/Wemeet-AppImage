#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --needed --noconfirm \
	libxtst        \
	nss            \
	pipewire-audio \
	pipewire-jack  \
	ttf-dejavu     \
	wayland

# Comment this out if you need an AUR package
make-aur-package wemeet-bin

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

# Let dependency detection find the Qt libraries used by QtWebEngineProcess.
ldconfig /usr/lib/wemeet

# If the application needs to be manually built that has to be done down here

# if you also have to make nightly releases check for DEVEL_RELEASE = 1
#
# if [ "${DEVEL_RELEASE-}" = 1 ]; then
# 	nightly build steps
# else
# 	regular build steps
# fi

# Note that when building manually, you want to output the version of the
# application to a ~/version file and remove VERSION from make-appimage.sh
