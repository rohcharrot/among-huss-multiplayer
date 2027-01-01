# Making mods

## The easy way
In the game: MODS, then M (MAKE UR OWN). Make cards and enemies with the arrow keys, press SAVE and its on. On windows, ENTER on PICTURE lets u use ur own PNG.

To play it with a friend, they need it too: open ur mod, COPY FOR A FRIEND, send them the text, and they press PASTE A MOD.

## With files
The rest of this page is for people who want to write the file themselves.

A mod is a folder with a `mod.json` and, if you want, some PNG pictures. There is no code in it, so everybody can make one and nothing in it can run on somebody's computer.

## Try it in your game
1. Next to `Among Huss.exe`, make a folder called `mods`, and in it a folder for your mod, like `mods/my-mod`. Only a-z, 0-9, - and _ in the name.
2. Put a `mod.json` in there. Copy one from [`src`](src) to start with.
3. In the game: MODS, INSTALLED, pick yours, TURN ON. After changing something, open MODS again.

If there is a mistake in it, the MODS screen tells you.

## mod.json
```json
{
  "name": "MY MOD",
  "by": "your name",
  "version": "1",
  "about": "what it does, in one or two sentences",
  "cards": [
    { "name": "BIG SHOES", "text": ["u run 10% faster", "and dash further"], "kind": "upgrade", "max": 2,
      "picture": "shoe.png", "picture2": "spr_crewmate", "tint": "#FFC83C",
      "does": { "speed": 1.1, "dash": 1.2 } }
  ],
  "enemies": [
    { "name": "BOB", "tip": "dont let him touch u", "picture": "bob.png", "frames": 4, "fps": 8, "size": 60,
      "tint": "#FF5050", "move": "chase", "speed": 0.7, "damage": 1 }
  ],
  "pictures": { "spr_amogu": "my-amogu.png" }
}
```
Leave out what you dont need.

### Cards (up to 20)
- `kind`: `upgrade`, `curse`, `late curse` (from round 15) or `greater curse` (after bosses)
- `max`: how often the team can get it, 1 to 5
- `does`: what it changes.

| these multiply, 1.1 = 10% more | |
|---|---|
| `speed` | running and dashing |
| `dash` | how far a dash goes |
| `magnet` | how far away amogus fly to you |
| `amogus` | how many there are each round |
| `tinky` | how fast Tinky Winky is |
| `combo` | how long combos last |
| `events` | how often events happen |

| these add | |
|---|---|
| `hearts` | max hearts |
| `heal` | hearts back every round |
| `shield` | seconds of forcefield at the start of a round |
| `luck` | chance that a hit doesnt count, 0.1 = 10% |
| `air` | seconds of air in vents |
| `safe` | seconds you are safe after a hit |

### Enemies (up to 4, and 8 at once from all mods)
- `move`: `chase` follows you, `dash` comes closer and then charges, `orbit` flies around you and dives in, `wander` just walks around
- `speed`: 1 is as fast as a player. `damage`: 1 or 2 hearts. `size`: 24 to 160
- `frames`: when the picture is a strip with the frames next to each other
- `sound`: one of the game's sounds, like `snd_enrage`
- `banner`: a 1280x720 PNG for the NEW FOE screen. Without one the game makes a simple one

### Pictures (up to 30)
`"spr_amogu": "file.png"` changes a picture of the game. It keeps its size. For an animated one: `{ "file": "strip.png", "frames": 5 }`. Only you see these.

Everywhere a picture goes you can use a PNG of yours (up to 2 MB) or one from the game, like `spr_camel`.

## Put it in the mod browser
1. Fork this repo and put your folder in `market/src/`.
2. Run `python market/pack.py`. It checks everything and makes the files the game downloads.
3. Open a pull request.

Only use pictures you are allowed to share.

## With friends
When you host, everybody gets your cards and enemies. If a friend doesnt have a mod, the game downloads it from the mod browser and they join again. A mod that isnt in the browser has to be sent to them.
