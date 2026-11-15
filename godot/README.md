# Night Fare: Godot project

The demo build. Plan in `../10-demo-plan.md`, chunks in `../11-backlog.md`.

## Run

1. Install Godot 4.7.2 (standard build, not .NET).
2. In Godot's project manager, choose Import and pick `godot/project.godot`.
3. Press F5.

| Keyboard and mouse | Controller | Action |
|---|---|---|
| W / S (or up / down) | RT / LT | Accelerate / brake, then reverse |
| A / D (or left / right) | Left stick | Steer |
| R | | Put the cab back at the start |
| F | Back | Free camera on or off |
| W A S D, Q / E, Shift, mouse | Sticks, LB / RB, L3 | Fly the free camera: move, down / up, faster, look |

## What is here

A grey street with a junction, and a cab made of simple shapes that drives like the browser proof of concept. Lit as a flat evening for now; night lighting is chunk P1-03.

## Layout

| Path | Contents |
|---|---|
| `config/game_config.gd` | Every tuning number, with its default (NF-03) |
| `config/game_config.tres` | The config resource. Open it in Godot to change numbers in the Inspector |
| `scenes/main.tscn` | The one scene. It only starts `scripts/main.gd` |
| `scripts/` | Everything else. The scene is built by scripts when the game starts |
| `assets/` | Downloaded asset packs go here, each recorded in `CREDITS.md` |

## Notes

- Godot writes a `.uid` file beside each script the first time it opens the project. They are safe to leave alone.
- Tuning: change a number in `game_config.tres`, press F5 again.
