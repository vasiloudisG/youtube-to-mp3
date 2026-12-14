#!/bin/bash
# One-line install for Mac. In Terminal run:
#   curl -fsSL https://raw.githubusercontent.com/vasiloudisG/youtube-to-mp3/main/install.sh | bash
set -e
echo "Downloading YouTube to MP3..."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL https://github.com/vasiloudisG/youtube-to-mp3/archive/refs/heads/main.tar.gz | tar -xz -C "$tmp"
bash "$tmp/youtube-to-mp3-main/install-mac.command" < /dev/tty
