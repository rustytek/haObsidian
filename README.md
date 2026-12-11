# haObsidian

Experimental Home Assistant add-on repository for running [Obsidian](https://obsidian.md) in a browser on an amd64 Home Assistant OS system.

[![Open your Home Assistant instance and show the add add-on repository dialog with this repository URL pre-filled.](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Frustytek%2FhaObsidian)

## Overview

This repository contains Home Assistant add-on packaging for the upstream [LinuxServer.io Obsidian image](https://github.com/linuxserver/docker-obsidian). The upstream image runs the Obsidian desktop application and streams its interface to a web browser.

The repository contains packaging and documentation only. It does not contain Obsidian source code, an Obsidian vault, or any user notes.

**Status:** experimental. The add-on is marked `stage: experimental` in `obsidian/config.yaml`, and this repository contains no automated tests, CI, or documented live-install validation.

## Capabilities

- Provides a Home Assistant add-on repository through `repository.yaml` with one add-on in `obsidian/`.
- Uses version `1.12.7` of the upstream `lscr.io/linuxserver/obsidian` image.
- Restricts availability to the `amd64` architecture.
- Exposes the upstream web interface on host ports `3000/tcp` (HTTP) and `3001/tcp` (HTTPS with a self-signed certificate).
- Starts automatically with Home Assistant by default (`boot: auto`); ingress is disabled.
- Mounts Home Assistant shared storage at `/share` read-write, SSL material at `/ssl` read-only, and add-on-specific configuration storage through the `addon_config` mapping.
- Uses a cold backup mode, so Home Assistant stops the add-on while backing it up.
- Defines user-interface fields for timezone, username, and password — but see the important caveat below before relying on them.

## Important implementation caveat

`obsidian/config.yaml` sets `image: "lscr.io/linuxserver/obsidian"`. Home Assistant therefore pulls the upstream image directly instead of building the local `obsidian/Dockerfile`. As a result, `obsidian/run.sh` is not executed during a normal Supervisor installation. The configuration also does not set `legacy: true`, so the Supervisor does not pass the top-level options through as container environment variables.

That means the add-on's `TZ`, `CUSTOM_USER`, and `PASSWORD` options are written to `/data/options.json` but are not currently consumed by the running upstream container:

- The username/password fields do **not** reliably enable web authentication.
- The custom timezone field does **not** control the container timezone; the Supervisor supplies the system timezone directly.
- The startup wrapper and its log output are inactive.

Until this is corrected and verified on a live system, treat the web interface as **unauthenticated** and do not expose it beyond a network you fully control.

## Installation

Only install this as an experimental add-on, preferably on a test or carefully access-controlled system.

1. Click the button above, or manually add this repository URL in **Settings → Add-ons → Add-on Store → ⋮ → Repositories**:

   ```text
   https://github.com/rustytek/haObsidian
   ```

2. Refresh the store, find **Obsidian**, and install it.
3. Start the add-on.
4. Open `https://<home-assistant-host>:3001` in a browser. A certificate warning is expected because the upstream image uses a self-signed certificate.

Port `3000` is unencrypted HTTP; prefer HTTPS on port `3001`.

## Data storage and backups

No vault is included or created by this repository. Vault location is chosen inside Obsidian at runtime.

- `/data` is the add-on's private persistent storage and is included in Home Assistant add-on backups.
- The `addon_config` mapping is intended to provide persistent, backed-up add-on configuration storage that aligns with the upstream image's `/config` directory on current Supervisor versions.
- `/share` is persistent shared storage, but it is shared with other add-ons and is not part of the add-on's own backup.

Because no live persistence test is documented in this repository, verify with disposable test notes before trusting important vault data to any location. Confirm that notes survive at least an add-on restart and an add-on update/recreation.

This packaging does not configure Obsidian Sync, Git sync, or any other cloud synchronization. Any sync or network behavior enabled inside Obsidian or its plugins is user-configured and outside this repository.

## Security

- Treat the interface as unauthenticated in the current implementation.
- Do not expose ports `3000` or `3001` to the internet or an untrusted LAN. If remote access is needed, use a strongly authenticated private network path and keep the ports otherwise restricted.
- HTTP basic authentication in the upstream image is only casual protection even when correctly wired; it is not a substitute for network-level authentication.
- The add-on sets `PUID=0` and `PGID=0`, so the containerized application runs with root user/group IDs inside the container. This increases the impact of a compromise.
- A password entered in the add-on options is stored in the add-on configuration but is currently unused by the container. Do not reuse an important password there.
- Notes and vault backups can contain highly sensitive information. Treat Home Assistant backups containing the vault as private data.

## Limitations / non-goals

- Experimental and not verified by automated tests or CI.
- amd64 only; other architectures are not offered even if the upstream image publishes them.
- No Home Assistant ingress integration and no configured **Open Web UI** button.
- No authentication is guaranteed in the current implementation.
- Default host-port mappings `3000` and `3001` may conflict with other services.
- No vault import/export, migration, backup-management, or synchronization tooling is provided beyond normal Home Assistant add-on backup behavior.
- Persistence behavior is environment-dependent and not validated in the repository.
- The upstream Obsidian/Electron streaming image is relatively large and can require substantial memory/CPU compared with a native note-taking client.
- Only English UI translation metadata is included.
- No license file is currently present, so the repository does not formally grant a license despite an earlier README statement that said MIT.
- This is not a standalone Docker Compose project and does not include commands for running outside Home Assistant.

## Development and verification

There is no application build step, test suite, or CI configuration in this repository. The only local shell script is `obsidian/run.sh`; a syntax-only check is:

```bash
bash -n obsidian/run.sh
```

That check does not validate the add-on runtime. Meaningful verification requires installing the repository on an amd64 Home Assistant OS test system and checking image selection, port reachability, authentication behavior, vault persistence across restart/recreation, and backup/restore behavior.

## License

No `LICENSE` file is currently included in this repository.
