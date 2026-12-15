#!/bin/bash
# Installs "YouTube to MP3" as a normal Mac app in the Applications folder.
set -e
cd "$(dirname "$0")"
APPDIR="$HOME/Library/Application Support/YouTube to MP3"
if [ -w /Applications ]; then APPS=/Applications; else APPS="$HOME/Applications"; mkdir -p "$APPS"; fi
BUNDLE="$APPS/YouTube to MP3.app"

echo "Installing YouTube to MP3..."
python3 -c "import sys; sys.exit(sys.version_info < (3, 11))" 2>/dev/null || { echo "Python 3.11 or newer is needed. Install it from python.org, then run this again."; open https://www.python.org/downloads/; read < /dev/tty; exit 1; }

echo "Copying files..."
mkdir -p "$APPDIR"
cp youtube_mp3.py requirements.txt icon.png "$APPDIR/"

echo "Setting up, this takes about a minute..."
[ -x "$APPDIR/.venv/bin/python" ] || python3 -m venv "$APPDIR/.venv"
"$APPDIR/.venv/bin/python" -m pip install -q --disable-pip-version-check -U -r "$APPDIR/requirements.txt"

echo "Creating the app..."
rm -rf "$BUNDLE"
mkdir -p "$BUNDLE/Contents/MacOS" "$BUNDLE/Contents/Resources"
cp icon.icns "$BUNDLE/Contents/Resources/AppIcon.icns"
cat > "$BUNDLE/Contents/MacOS/YouTubeToMP3" <<'SCRIPT'
#!/bin/bash
APPDIR="$HOME/Library/Application Support/YouTube to MP3"
cd "$APPDIR" && exec .venv/bin/python youtube_mp3.py >/dev/null 2>&1
SCRIPT
chmod +x "$BUNDLE/Contents/MacOS/YouTubeToMP3"
cat > "$BUNDLE/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>YouTube to MP3</string>
    <key>CFBundleDisplayName</key><string>YouTube to MP3</string>
    <key>CFBundleIdentifier</key><string>local.youtube-to-mp3</string>
    <key>CFBundleVersion</key><string>1.0</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleExecutable</key><string>YouTubeToMP3</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
</dict>
</plist>
PLIST
touch "$BUNDLE"   # make Finder pick up the icon

echo
echo "All done! \"YouTube to MP3\" is in $APPS."
open -R "$BUNDLE"
