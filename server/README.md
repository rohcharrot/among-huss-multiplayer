# Among Huss server

Keeps the list for the in-game SERVER BROWSER and passes messages between players, so nobody needs Radmin or open ports.
Players never see each other's IP.

It also keeps the progress of linked devices in one file, `data/profiles.json`. No IPs are saved in it. Set `DATA_FILE` to put it somewhere else.

You need a computer that stays on (a cheap VPS is fine) and a domain or subdomain, for example `huss.example.com`.

## On a VPS
1. In the domain's DNS, add an **A record** for `huss` that points to the VPS's IP.
2. Install Node.js 18 or newer and [Caddy](https://caddyserver.com/docs/install), and open ports 80 and 443.
3. Copy this folder over, then run `npm install --omit=dev` in it.
4. Put this in `/etc/caddy/Caddyfile`, then run `sudo systemctl reload caddy`. Caddy gets the HTTPS certificate by itself.

       huss.example.com {
           reverse_proxy localhost:8787
       }

5. Start it: `TRUST_PROXY=1 npm start`. To keep it running after you log out, use a tool like pm2 or systemd.

## With Docker (Render and similar)
Use the `Dockerfile` in this folder and set `TRUST_PROXY=1` if the host puts a proxy in front. It uses the `PORT` variable if there is one, or 8787.

It also downloads the browser version of the game and serves it at `/play/`. It gets the newest release, so deploy again after a new one comes out. Without Docker, extract `among-huss-web.zip` from the release into `public/play` next to `server.js`.

**Keep the linked devices:** on Render the disk is wiped on every deploy. The progress then comes back when a linked device opens the game or finishes a run. To keep it, add a disk and set `DATA_FILE` to a file on it, for example `/data/profiles.json`.

## Check it
Open `https://huss.example.com` in a browser. It should say "Among Huss relay is running".

## Tell the game
Put `wss://huss.example.com` on its own line in `server.txt`, next to `Among Huss.exe`. Everyone needs the same file.

Set `TRUST_PROXY=1` only when Caddy, nginx or Cloudflare is in front. Anyone who knows the address can see the list and join open games.
