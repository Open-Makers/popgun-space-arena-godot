# PopGun Space Arena (Godot)

Standalone **Godot 4.8+** multiplayer demo game powered by the [PopGun Godot SDK](https://github.com/Open-Makers/popgun-godot-sdk).

Connect to a hosted PopGun server from your PopGun Server Panel (`<YOUR_SERVER_HOST>:<PORT>`). This repository contains only the game client; it does not include a game server.

## Quick Start

1. Install the pinned PopGun Godot SDK (see [`.popgun-sdk-version`](.popgun-sdk-version), currently `v0.28.1`) into `addons/popgun/`:
   ```bash
   ./scripts/install-sdk.sh
   ```
2. Open `project.godot` in **Godot 4.8+** (main scene: `res://demo.tscn`) and press **F5**.

## Install (macOS Homebrew)

```bash
brew tap open-makers/popgun-games
brew trust open-makers/popgun-games
brew install --cask open-makers/popgun-games/popgun-arena
```

## Releases

Prebuilt packages for macOS, Windows, and Linux are published on [GitHub Releases](https://github.com/Open-Makers/popgun-space-arena-godot/releases) with `SHA256SUMS.txt` and SLSA build provenance attestations.

### How to Release

1. Ensure `main` is green and tag a commit on `main`:
   ```bash
   git tag -a vX.Y.Z -m "vX.Y.Z"
   git push origin vX.Y.Z
   ```
2. Watch the `Release` workflow complete on GitHub Actions.
3. Bump the Homebrew tap immediately (or wait for its 30-minute schedule):
   ```bash
   gh workflow run bump.yml -R Open-Makers/homebrew-popgun-games
   ```

## License

Source code is licensed under the **MIT License** (see [`LICENSE`](LICENSE)). Third-party assets follow [`CREDITS.txt`](CREDITS.txt).
