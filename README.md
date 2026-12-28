# Among Huss Multiplayer

Unofficial multiplayer mod for the Among Huss demo. The original game is by NajdokiDev.

## How to play
1. Press **Code > Download ZIP** and extract it.
2. Run `Among Huss.exe` and pick **MULTIPLAYER**.
3. One player hosts and picks the map, and everyone else joins by IP. If you're not on the same wifi, use something like Radmin VPN.

Everyone needs the same version. The mod's code is in `mod_source`.

## Updating
Close the game and double-click `Update.bat`. This repo is private, so do this once first:
1. Get invited to this repo and accept the invite.
2. Run `winget install GitHub.cli` in a terminal.
3. Open a new terminal and run `gh auth login --web`.

## Bosses
- Round 16: Roaring Knight
- Round 25: Evil Scary (on the map: get every amogu while it hunts you)
- Round 35: King Dice (hold right click to shoot)
- Round 45: Mario (run into his side, don't get jumped on)

Every 10th round is a special round.

After round 50 the map switches. After each boss you remove one thing for good, then take a greater curse.

## Server browser
**MULTIPLAYER > FIND A GAME** lists open games. Games on the same wifi always show up. For games over the internet, someone has to run the small server in `server/` (steps are in `server/README.md`) and put its address in `server.txt`.
