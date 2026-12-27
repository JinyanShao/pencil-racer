# Pencil Racer

[![CI](https://github.com/JinyanShao/pencil-racer/actions/workflows/ci.yml/badge.svg)](https://github.com/JinyanShao/pencil-racer/actions/workflows/ci.yml)
[![Godot 4.6](https://img.shields.io/badge/Godot-4.6-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/JinyanShao/pencil-racer)](https://github.com/JinyanShao/pencil-racer/releases)

A 3D arcade racing prototype made with Godot 4.6, styled as a notebook page
drawn with blue pencil.

## Current Features

- Third-person arcade driving with Jolt Physics 3D (`PlayerDriver` in `scenes/vehicle.tscn`)
- Notebook and blue-pencil sketch visual style (`Forward Plus`, 1280×720 default viewport)
- Closed-loop playable track (`res://scenes/pencil_racer.tscn`)
- Minimal runtime HUD displaying live vehicle speed (`KM/H`) and track minimap marker
- Standalone `AIDriver` script (`scripts/ai_driver.gd`) sharing the `Vehicle` control interface (not wired into the default `scenes/pencil_racer.tscn` scene)

## Requirements

- **Engine**: Godot 4.6 stable (`Forward Plus` renderer, `Jolt Physics` 3D engine)
- **OS**: macOS, Linux, or Windows desktop
- **Optional CLI tools**: `make` and `python3` for project validation and headless checks

## Quick Start

Clone the repository and launch the project directly with Godot 4.6 (or open `project.godot` from the Godot Project Manager):

```bash
git clone https://github.com/JinyanShao/pencil-racer.git
cd pencil-racer
godot --path .
```

You can also use the included [Makefile](Makefile) targets for common workflows:

```bash
make run       # Launch the project in Godot
make check     # Run headless resource import and startup check
make validate  # Verify project.godot and all res:// asset references
```

## Usage

1. Run the default scene (`scenes/pencil_racer.tscn`) from the Godot editor or via `godot --path .`.
2. Drive the vehicle around the closed-loop notebook track using keyboard or gamepad controls.
3. Observe the HUD and track centerline visualization, or inspect `scripts/ai_driver.gd` and `scripts/player_driver.gd` to compare autonomous vs. manual steering inputs.

### Controls

| Input | Action |
| --- | --- |
| `W` / `Up Arrow` / Right Trigger | Accelerate |
| `S` / `Down Arrow` / Left Trigger | Brake / Reverse |
| `A` / `D` / `Left` / `Right Arrow` / Left Stick | Steer |

### Project Structure

- `scenes/` — Main track (`pencil_racer.tscn`) and vehicle (`vehicle.tscn`) scenes
- `scripts/` — Vehicle physics, player & AI drivers, camera follow, HUD, and track centerline
- `models/`, `sprites/`, `audio/` — 3D meshes, 2D sprites, and sound effects
- `docs/images/` — Gameplay and AI demonstration screenshots
- `.github/workflows/ci.yml` — Automated asset validation and Godot 4.6 headless check

## Screenshots

Early visual snapshot from the baseline prototype (taken before the placeholder
`LAP`/`POS` and button glyphs were removed from the HUD):

![Early baseline visual snapshot](docs/images/gameplay.png)

Static track topology diagram plotting the ordered centerline, track
boundaries, and a partial test path segment (not a live in-game screenshot):

![Static track topology diagram](docs/images/ai-demo.png)

## Project Status

Work in progress. Pencil Racer is currently a prototype, not a complete racing
game: race management, opponent fields, rankings, and multiplayer are not yet
implemented. See [CHANGELOG.md](CHANGELOG.md) for recent updates.

## Credits

Pencil Racer uses [KenneyNL/Starter-Kit-Racing](https://github.com/KenneyNL/Starter-Kit-Racing)
as its original racing foundation. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)
for included third-party material and attribution.

## Author

Jinyan Shao

## License

Pencil Racer original work is available under the [MIT License](LICENSE).
Third-party components remain under their respective licenses; see
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
