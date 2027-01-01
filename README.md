# PopGun Space Arena (Godot)

Standalone **Godot 4.8+** multiplayer demo game powered by the [PopGun Godot SDK](https://github.com/Open-Makers/popgun-godot-sdk).

Connect to a hosted PopGun server from your PopGun Server Panel (`<YOUR_SERVER_HOST>:<PORT>`). This repository contains only the game client; it does not include a game server.

## Quick Start

1. Install the pinned PopGun Godot SDK into `addons/popgun/`:
   ```bash
   ./scripts/install-sdk.sh
   ```
2. Open `project.godot` in **Godot 4.8+** (main scene: `res://demo.tscn`) and press **F5**.

## Releases

Prebuilt packages for macOS, Windows, and Linux are published on [GitHub Releases](https://github.com/Open-Makers/popgun-space-arena-godot/releases) with `SHA256SUMS.txt` and SLSA build provenance attestations.

## License

Source code is licensed under the **MIT License** (see [`LICENSE`](LICENSE)). Third-party assets follow [`CREDITS.txt`](CREDITS.txt).
