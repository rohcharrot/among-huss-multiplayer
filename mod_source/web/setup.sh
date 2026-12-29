#!/usr/bin/env bash
# puts the browser version on the vps next to the relay, at https://YOUR-DOMAIN/play/
# run as root. it also checks for a new release every 15 minutes
set -euo pipefail
REPO=rohcharrot/among-huss-multiplayer
WEB=/opt/huss-web
CF=/etc/caddy/Caddyfile
[ "$(id -u)" = 0 ] || { echo "Run this as root"; exit 1; }
command -v unzip >/dev/null || { apt-get update && apt-get install -y unzip; }

cat > /usr/local/bin/huss-web-update <<'U'
#!/usr/bin/env bash
set -euo pipefail
REPO=rohcharrot/among-huss-multiplayer
WEB=/opt/huss-web
url="$(curl -s -m 20 -o /dev/null -w '%{redirect_url}' "https://github.com/$REPO/releases/latest")"
new="${url##*/releases/tag/}"
[[ "$new" =~ ^v[0-9][0-9.]*$ ]] || { echo "cant reach github"; exit 1; }
[ "$(cat "$WEB/version.txt" 2>/dev/null || true)" = "$new" ] && exit 0
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
curl -sSL --fail --retry 2 -o "$tmp/web.zip" "https://github.com/$REPO/releases/download/$new/among-huss-web.zip"
unzip -q "$tmp/web.zip" -d "$tmp/web"
[ -s "$tmp/web/game.unx" ] && [ -s "$tmp/web/index.html" ]
mkdir -p "$WEB"
cp -r "$tmp/web/." "$WEB/"
chmod -R a+rX "$WEB"
echo "$new" > "$WEB/version.txt"
echo "browser version is now $new"
U
chmod +x /usr/local/bin/huss-web-update
/usr/local/bin/huss-web-update
echo "*/15 * * * * root /usr/local/bin/huss-web-update >/dev/null 2>&1" > /etc/cron.d/huss-web

if ! grep -q "huss-web" "$CF"; then
    grep -Eq '^[[:space:]]*reverse_proxy localhost:8787[[:space:]]*$' "$CF" || { echo "Couldnt find the relay in $CF, nothing changed there"; exit 1; }
    cp "$CF" "$CF.before-web"
    awk '/^[[:space:]]*reverse_proxy localhost:8787[[:space:]]*$/ && !d {
        print "    redir /play /play/"
        print "    handle_path /play/* {"
        print "        root * /opt/huss-web"
        print "        header Cache-Control no-cache"
        print "        file_server"
        print "    }"
        print "    handle {"
        print "        reverse_proxy localhost:8787"
        print "    }"
        d=1; next } { print }' "$CF.before-web" > "$CF"
    if ! caddy validate --config "$CF" --adapter caddyfile >/dev/null 2>&1; then
        cp "$CF.before-web" "$CF"
        echo "Caddy didnt like the change, so I put the old settings back"
        exit 1
    fi
    systemctl reload caddy
fi
echo "Done! Open https://YOUR-DOMAIN/play/"
