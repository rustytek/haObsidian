# haObsidian

Home Assistant add-on for running [Obsidian.md](https://obsidian.md) in your browser.

[![Open your Home Assistant instance and show the add add-on repository dialog with this repository URL pre-filled.](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Frustytek%2FhaObsidian)

## Quick Install

1. Click the button above, or manually add this repository URL in
   **Settings → Add-ons → Add-on Store → ⋮ → Repositories**:

   ```
   https://github.com/rustytek/haObsidian
   ```

2. Refresh the store, find **Obsidian** under "Local add-ons", and install.
3. Configure your timezone (and optional auth credentials) in the add-on config.
4. Start the add-on and open `https://<your-ha-ip>:3001` in your browser.

## Upgrading

When a new Obsidian version is available, this repo will be updated with the
new version tag. Home Assistant will show an update notification on the add-on
page — click **Update** and your vault data is preserved.

## Security

- **Recommended:** Access via Tailscale only. No ports need to be exposed to
  the internet.
- Optional KasmVNC username/password authentication for LAN access.
- Vault data stays on your device — no cloud sync involved.

## Architecture

This add-on wraps the [LinuxServer.io Obsidian Docker image](https://github.com/linuxserver/docker-obsidian),
which runs the official Obsidian AppImage inside a KasmVNC container. The
add-on config maps HA options to LinuxServer.io environment variables.

## License

MIT
