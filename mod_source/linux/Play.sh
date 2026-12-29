#!/usr/bin/env bash
# gets the newest version if there is one, then starts the game
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1
bash ./Update.sh
chmod +x ./AmongHuss 2>/dev/null
missing="$(ldd ./AmongHuss 2>/dev/null | awk '/not found/ {print $1}' | sort -u | tr '\n' ' ')"
if [ -n "$missing" ]; then
    echo
    echo "The game needs these first: $missing"
    echo "Ubuntu, Debian, Mint, Pop: sudo apt install libcurl3-gnutls libopenal1 libglu1-mesa libxxf86vm1 libxrandr2 libxfixes3 libpulse0"
    echo "Arch, SteamOS desktop:     sudo pacman -S libcurl-gnutls openal glu libxxf86vm libxrandr libxfixes libpulse"
    read -r -p "Press enter to close" _
    exit 1
fi
exec ./AmongHuss
