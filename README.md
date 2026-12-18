# HexOS apps

HexOS Anywhere: Open your apps from anywhere.

- Umbrel: add https://github.com/eshtek/hexos-apps under Community App Stores.
- ZimaOS and CasaOS: add https://github.com/eshtek/hexos-apps/archive/refs/heads/main.zip as an App Store source.
- Unraid: save `templates/hexos-anywhere.xml` as a user template, then choose it under Add Container on the Docker tab.
- Any system with Docker: run the image `ghcr.io/eshtek/anywhere`.
- Linux and macOS without Docker: `curl -fsSL https://raw.githubusercontent.com/eshtek/hexos-apps/main/install.sh | sh`

Guides for each system: https://docs.hexos.com/features/remote-access/standalone
