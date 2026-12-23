#!/bin/sh

set -eu

ARCH=$(uname -m)
VERSION=$(pacman -Q wemeet-bin | awk '{print $2; exit}') # example command to get version of application here
export ARCH VERSION
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook:wayland-is-broken.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/scalable/apps/wemeet.svg
export DESKTOP=/usr/share/applications/wemeetapp.desktop
export MAIN_BIN=wemeetapp
export STRACE_BINARY=wemeetapp
export DEPLOY_PULSE=1
export QT_LOCATION=/usr/lib/wemeet

mkdir -p ./AppDir/bin
cp -a /opt/wemeet/bin/. ./AppDir/bin/

# Deploy dependencies
quick-sharun ./AppDir/bin/* \
	"$QT_LOCATION"/*.so \
	"$QT_LOCATION"/resources \
	"$QT_LOCATION"/translations \
	/usr/share/licenses/wemeet-bin

# Additional changes can be done in between here
sed -i 's|^Prefix.*|Prefix = ../lib/wemeet|' ./AppDir/bin/qt.conf
sed -i 's|^Exec=.*|Exec=wemeetapp %u|;s|^Name=.*|Name=Wemeet|' \
	./AppDir/wemeetapp.desktop
echo libwemeetwrap.so >> ./AppDir/.preload
cat >> ./AppDir/.env <<'EOF'
QT_AUTO_SCREEN_SCALE_FACTOR=1
QT_STYLE_OVERRIDE=fusion
IBUS_USE_PORTAL=1
QTWEBENGINEPROCESS_PATH=${SHARUN_DIR}/bin/QtWebEngineProcess
EOF
cat > ./AppDir/bin/04-wemeet.hook <<'EOF'
if [ "${XDG_SESSION_TYPE:-}" = wayland ]; then
	export WEMEET_XWAYLAND=1
fi
EOF

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Test the app for 12 seconds, if the test fails due to the app
# having issues running in the CI use --simple-test instead
DISABLE_AUTO_UPDATES=1 quick-sharun --test ./dist/*.AppImage
