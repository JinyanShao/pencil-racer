# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.1] - 2026-12-09

### Added
- GitHub Actions CI workflow (`.github/workflows/ci.yml`) for `res://` asset validation and Godot 4.6 headless import/startup checks.
- Root `Makefile` with `run`, `import`, `check`, `validate`, and `clean` targets.
- `CHANGELOG.md` and repository status badges in `README.md`.

### Changed
- Expanded `README.md` with `Quick Start` and `Usage` sections, bash launch commands, full keyboard/gamepad controls, runtime environment details, and project structure overview.

## [0.1.0] - 2026-09-14

### Added
- Initial public release of Pencil Racer in Godot 4.6 (`Forward Plus` + `Jolt Physics`).
- Third-person arcade vehicle physics shared between `PlayerDriver` and `AIDriver`.
- Notebook and blue-pencil sketch visual aesthetic with closed-loop track, HUD, and track centerline visualization.
