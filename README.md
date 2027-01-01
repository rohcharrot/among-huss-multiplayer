# Among Huss - Multiplayer

Unofficial multiplayer mod for the Among Huss demo. The original game was created by NajdokiDev: https://gamejolt.com/games/AmongHuss/1134532.

## How to play
1. Download `among-huss-multiplayer.zip` from the [latest release](https://github.com/rohcharrot/among-huss-multiplayer/releases/latest), then extract it.
2. Open Play.bat after it finishes!

### Linux
Download `among-huss-linux.tar.gz` from the same page, extract it, then run `./Play.sh` in a terminal. It is for normal 64-bit PCs. If something is missing, it tells you what to install.

### Mac
Download `among-huss-mac.tar.gz` and extract it. It needs macOS 12 or newer. The first time, open Terminal, type `bash ` with a space after it, drag `Play.command` into the window and press enter. macOS blocks downloaded apps that arent from a paid Apple developer, and this unblocks only this folder. After that you can double-click `Play.command`.

### Browser
`among-huss-web.zip` is the browser version, for people who host it on a website. The server in the `server` folder can host it too, at `/play/`. In the browser you play with others through FIND A GAME, not JOIN BY IP.

It works on phones too: hold it sideways and use the buttons on the screen. Hold the ability button and drag to aim. Older phones may not have enough memory for it.

Linux, Mac and browser are new and havent been tested yet.

## Multiplayer
- **FIND A GAME** shows every public lobby. You can also join one that already started, and you play from the next round.
- **JOIN BY CODE** is for private lobbies. The host sets that in LOBBY SETTINGS, and the code is in the top right of the lobby.
- If the host leaves, the next player in the list becomes the host (not for JOIN BY IP).
- Luigi, Susie, Sans and the Noob can each be picked by one person per lobby. Anybody can be a crewmate.
- Susie: almost getting hit fills her TP bar. SPACE swings her axe, and holding it fires a Rude Buster for 75 TP. Hit a stunned enemy to knock it into the others.
- Sans: tap SPACE to teleport to the cursor, hold it to pull amogus over. Both use the energy he dodges with.
- Noob: SPACE builds a kart. Up to 2 friends can ride on it, and it takes one hit for everybody. SPACE again jumps out and the empty kart runs over the next enemy.
- **Chat** in the lobby and on the results screen: press T or click the bubble.
- Hold **TAB** for the map. It shows you and your teammates.

- **GAME RULES** in LOBBY SETTINGS: starting hearts, extra lives, continues, events, bosses, special rounds, curses and starting cards.
- When everybody dies you can vote to continue, once every 25 rounds. This works solo too.

## Stats and linked devices
STATS is in the main menu: highest rounds, runs, time, bosses, deaths and more. They are only saved on your device, and nobody else can see them. The file is scrambled, so changing a number in it breaks it. Runs with changed GAME RULES dont count for the highest round.

LINK A DEVICE puts your progress, look and outfits together on two devices. Only link your own devices, because it cant be undone.

## Mods
MODS in the main menu has a mod browser. Pick one, INSTALL, done. Mods can add cards, enemies and new pictures. They are only data and never code.

When you host, your friends get the cards and enemies of your mods too. To make your own or put it in the browser, read [Making mods](market/README.md).

## Controller
Plug it in and press a button. Left stick moves, A is dash or your ability, B parry, X taunt, Y vent, right stick aims or moves the cursor, RT clicks, Start pauses and holding a stick down opens the map. The hints on screen change to match.

## Updating
Play.bat gets the newest release and then starts the game, so you are always up to date. To only update, close the game and open Update.bat. The main menu also tells you when a new version is out.
