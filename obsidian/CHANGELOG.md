# Changelog

## 1.12.7

- Initial experimental release
- Uses LinuxServer.io Obsidian image tag `1.12.7`
- Web access on ports `3000` (HTTP) and `3001` (HTTPS with a self-signed certificate)
- Defines optional username/password configuration fields, but the current direct-image packaging does not wire them into the running container; treat the interface as unauthenticated until this is corrected and verified
- Declares persistent Home Assistant storage mappings, but vault persistence across restart/update has not been live-verified in this repository
- Uses cold backup mode
