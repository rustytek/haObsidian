# Obsidian — Home Assistant Add-on

Run [Obsidian.md](https://obsidian.md) as a self-hosted web application on your
Home Assistant OS instance. Access your second brain from any browser on your
local network or via Tailscale — no cloud sync required.

## How it works

This add-on pulls the official [LinuxServer.io Obsidian Docker image](https://docs.linuxserver.io/images/docker-obsidian/),
which packages the **official Obsidian AppImage** inside a KasmVNC container.
You get the full Obsidian desktop experience streamed to your browser.

## Access

After starting the add-on, open Obsidian at:

- **HTTP:**  `http://<your-ha-ip>:3000`
- **HTTPS:** `https://<your-ha-ip>:3001` (self-signed cert, recommended)

If you use Tailscale, replace `<your-ha-ip>` with your NUC's Tailscale IP or
MagicDNS hostname.

## Configuration

| Option | Required | Description |
|--------|----------|-------------|
| `TZ` | Yes | Your timezone (e.g. `America/Los_Angeles`) |
| `CUSTOM_USER` | No | Username for web UI authentication |
| `PASSWORD` | No | Password for web UI authentication |

**Security note:** If you access Obsidian only over Tailscale, authentication
is optional since Tailscale already authenticates at the network layer. If you
expose the ports on your LAN, set a username and password.

## Vault storage

Your Obsidian vault data persists in the add-on's `/data` directory, which
survives add-on restarts and updates. It is also included in Home Assistant
backups automatically.

You can additionally store vaults in the shared `/share` folder if you want
other add-ons or Samba to access them.

## Upgrading Obsidian

This add-on pins a specific version of the LinuxServer.io image. When a new
version is available:

1. A new release will be tagged in this repository with the updated version.
2. Home Assistant will show an **Update** button on the add-on details page.
3. Click Update — your vault data is preserved.

## Troubleshooting

- **Blank screen / crash:** The container needs shared memory. HAOS handles
  this automatically, but if you see issues, check your NUC has sufficient RAM.
- **Can't type:** Click inside the Obsidian window in your browser first.
  KasmVNC requires focus.
- **Certificate warning:** Expected — the HTTPS port uses a self-signed
  certificate. You can safely add an exception in your browser.
