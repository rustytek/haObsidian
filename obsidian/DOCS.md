# Obsidian — Home Assistant Add-on

Experimental Home Assistant packaging for running [Obsidian](https://obsidian.md) through the upstream [LinuxServer.io Obsidian image](https://docs.linuxserver.io/images/docker-obsidian/). The upstream image runs the Obsidian desktop application and streams its interface to a browser.

**Status:** experimental. There is no automated or documented live-install validation in this repository.

## Important current limitation

This add-on currently pulls the upstream LinuxServer.io image directly. The local wrapper files in this repository are not executed by a normal Supervisor installation.

As a result, the `CUSTOM_USER`, `PASSWORD`, and `TZ` fields shown in the add-on configuration are written to `/data/options.json` but are not reliably applied to the running container. In particular, do not rely on those fields to enable authentication.

Until this is fixed and verified, treat the web interface as **unauthenticated**.

## Access

After starting the add-on, open Obsidian at:

- **HTTPS:** `https://<home-assistant-host>:3001` — preferred; uses a self-signed certificate, so a browser warning is expected.
- **HTTP:** `http://<home-assistant-host>:3000` — unencrypted; avoid unless you understand the network risk.

This add-on does not use Home Assistant ingress, and no explicit Open Web UI button is configured.

Do not expose either port to the internet or an untrusted LAN. Use a strongly authenticated private network path for remote access.

## Configuration

The add-on configuration currently displays these fields:

| Option | Required | Intended purpose | Current behavior |
|--------|----------|------------------|------------------|
| `TZ` | Yes | Timezone for the container | Not read by the running image; the Supervisor supplies the system timezone directly |
| `CUSTOM_USER` | No | Username for upstream basic authentication | Not reliably applied |
| `PASSWORD` | No | Password for upstream basic authentication | Not reliably applied |

A password entered here is still stored in the add-on options even though it is not currently useful. Do not reuse an important password.

## Vault storage

No vault is included with the add-on. Choose or create the vault inside Obsidian.

- `/data` is private persistent add-on storage and is included in Home Assistant add-on backups.
- The add-on requests add-on-specific configuration storage through the `addon_config` mapping, intended to align with the upstream image's `/config` directory on current Supervisor versions.
- `/share` is persistent shared storage, but it is shared with other add-ons and is not part of this add-on's own backup.

Persistence has not been live-verified in this repository. Before trusting important notes, create disposable test notes and confirm they survive an add-on restart and an add-on update/recreation.

This add-on does not configure Obsidian Sync, Git sync, or any other cloud synchronization. Sync or network behavior enabled inside Obsidian or its plugins is user-configured.

## Backup behavior

The add-on uses cold backup mode. Home Assistant stops the add-on while creating a backup. Backup contents depend on where the vault is stored; vaults in `/share` are not part of the add-on backup.

Treat any backup containing vault data as sensitive.

## Troubleshooting

- **Blank screen or crashes:** The upstream Obsidian/Electron streaming image can require substantial memory/CPU. Check the add-on logs and available system memory.
- **Cannot type:** Click inside the streamed Obsidian window first so the browser session has focus.
- **Certificate warning:** Expected on port `3001` because the self-signed certificate is generated inside the upstream image.
- **Authentication prompt does not appear:** Expected in the current implementation; see the limitation above. Do not assume the interface is protected.
- **Notes missing after recreation:** Stop using the vault for important data and verify which container path was used. Repeat persistence testing with disposable notes before trusting the setup.
