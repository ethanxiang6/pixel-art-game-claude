# A Knight's Road

A side-scrolling pixel-art action RPG made in Godot 4.7. A knight wakes at a dead fire and
walks east through a kingdom that has been kept in one year for thirty.

Everything in it is generated: the art and the fonts by `tools/art`, the sound and music by
`tools/audio`. There are no outside assets.

## Playing

Open the folder in Godot 4.7 and press F5, or run an exported build (see below).

| | Keyboard and mouse | Controller |
|---|---|---|
| Walk | A / D | Left stick |
| Jump | W | A |
| Roll (hold to run) | Shift | B |
| Run without rolling | Ctrl | |
| Strike | Left mouse | X |
| Spell | Right mouse | RB |
| Bow | R, then left mouse | RT |
| Use, talk, read | E | Y |
| Quick item | Q | LB |
| Mount | F | LT |
| Pack / Map / Gear / Journal | Tab / M / G / J | D-pad up / right / down / left |
| Pause | Esc | Start |

Keys can be changed in Pause > Settings > Keys. Difficulty, volume, damage numbers, screen shake
and hints are on the Settings page too.

The game saves when you rest at a fire, walk into a new place, open a chest, move a quest on,
or close the window. Three save slots. Saves live in Godot's user folder
(`%APPDATA%\Godot\app_userdata\A Knight's Road` on Windows); each has a `.bak` beside it, the
save before, which is used if the save itself cannot be read.

## Where things are

| | |
|---|---|
| `src/` | The game's code: `core/` (autoloads), `player/`, `enemies/`, `bosses/`, `world/`, `ui/` |
| `data/` | What the game is made of: areas, enemies, gear, items, quests, the story and its cutscenes |
| `assets/` | Generated sprites, fonts, sound and music. Do not edit by hand |
| `docs/STORY.md` | The story bible |
| `docs/SCRIPT.md` | Every line in the game, generated from the data |
| `tools/art/` | The art generator (Python, Pillow) |
| `tools/audio/` | The sound and music generator (Python, numpy) |

## Rebuilding the generated files

```bash
python tools/art/gen_art.py        # every sprite sheet, the UI kit, the fonts, the icon (about 3 minutes)
python tools/audio/gen_audio.py    # every sound and the nine music loops
godot --headless --path . --import # let Godot pick the new files up
godot --headless --path . -- --story-out=docs/SCRIPT.md   # the full script, from the data
```

## Testing

The game plays itself. This runs every check (about eleven minutes) and writes screenshots to
the folder given:

```bash
godot --path . --windowed --resolution 960x540 -- --smoke=out
```

It ends with `SMOKE DONE, failures: N`. `--only=a,b` runs chosen sections; they are listed in
`src/core/debug.gd`. The run uses its own save slot and the shipped settings, and does not touch
yours.

## Test saves

To try something late without playing up to it, the game can write a save part-way through by
finishing its own quests in order (rewards, flags and all). It only writes to an empty slot, or
one it made before; slots count from 0, so 2 is the third on the title page.

```bash
godot --headless --path . -- --make-save=first_boss:2
```

`first_boss` stands the knight at the fire by the White Death's door, with the road behind him
walked and every quest that can be done by then done. `final_boss` stands him outside the Hollow
King's door: all twelve Keepers released, every story told but the last, the best gear forged all
the way. Others can be added in `src/core/test_saves.gd`.

## Making a build

`export_presets.cfg` has a Windows preset that writes `build/A Knight's Road.exe` with the game's
data inside it. It needs Godot's export templates (Editor > Manage Export Templates), then:

```bash
godot --headless --path . --export-release "Windows Desktop"
```
