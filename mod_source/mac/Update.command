#!/usr/bin/env bash
# gets the newest version from github. only replaces the game's own files, ur save is somewhere else
REPO=rohcharrot/among-huss-multiplayer
main() {
    DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || return 1
    echo "Checking for a new version..."
    local url new old tmp src
    url="$(curl -s -m 10 -o /dev/null -w '%{redirect_url}' "https://github.com/$REPO/releases/latest")"
    new="${url##*/releases/tag/}"
    if [[ ! "$new" =~ ^v[0-9][0-9.]*$ ]]; then
        echo "Couldnt check for updates. Is the internet on?"
        return 1
    fi
    old="$(tr -d '\r\n' < "$DIR/version.txt" 2>/dev/null)"
    if [ "$old" = "$new" ]; then
        echo "U have the newest version, $new."
        return 0
    fi
    echo "Downloading $new..."
    tmp="$(mktemp -d)" || return 1
    src="$tmp/among-huss-multiplayer"
    if curl -L --fail -# --retry 2 -o "$tmp/new.tar.gz" "https://github.com/$REPO/releases/download/$new/among-huss-mac.tar.gz" \
        && tar -xzf "$tmp/new.tar.gz" -C "$tmp" && [ -f "$src/Among Huss.app/Contents/Resources/game.ios" ] \
        && rm -f "$src/version.txt" && rm -rf "$DIR/Among Huss.app" && cp -R "$src/." "$DIR/"; then
        echo "$new" > "$DIR/version.txt"
        rm -rf "$tmp"
        echo "DONE! U have $new now."
        return 0
    fi
    rm -rf "$tmp"
    echo "The update didnt work this time."
    return 1
}
main "$@"; exit
