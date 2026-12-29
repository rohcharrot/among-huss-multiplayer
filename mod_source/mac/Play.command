#!/usr/bin/env bash
# gets the newest version if there is one, then starts the game
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1
# macs block apps from people who dont pay apple. this only unblocks this folder
xattr -dr com.apple.quarantine . 2>/dev/null
bash ./Update.command
if [ ! -d "Among Huss.app" ]; then
    echo "Among Huss.app is missing. Download the game again."
    exit 1
fi
chmod +x "Among Huss.app/Contents/MacOS/Mac_Runner" 2>/dev/null
open "Among Huss.app"
