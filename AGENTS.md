# AGENTS.md — haObsidian

This is the authoritative project and agent-instruction file for this repository. `CLAUDE.md` is a compatibility pointer only.

## Project overview

**haObsidian** is a small, experimental Home Assistant add-on repository that packages the upstream [LinuxServer.io Obsidian container image](https://github.com/linuxserver/docker-obsidian) so Obsidian can be used through a browser on an amd64 Home Assistant OS host.

The repository is packaging and documentation only. It does not contain Obsidian source code, an Obsidian vault, user notes, tests, CI, or a standalone application runtime.

- Repo: `https://github.com/rustytek/haObsidian`
- Add-on slug: `obsidian`
- Add-on version in `obsidian/config.yaml`: `1.12.7`
- Upstream image reference: `lscr.io/linuxserver/obsidian` with the Supervisor pulling the tag equal to the add-on `version`
- Stage: `experimental`
- Architecture: `amd64` only

## Repository layout

```text
repository.yaml              Home Assistant add-on repository metadata
README.md                    Human-facing overview, capabilities, limitations, and warnings
AGENTS.md                    This authoritative agent/project document
CLAUDE.md                    Pointer to this file
obsidian/
  config.yaml                Supervisor add-on metadata, options, ports, mounts, image reference
  Dockerfile                 Intended wrapper image definition; currently inactive in normal installs
  run.sh                     Intended options-to-environment wrapper; currently inactive
  README.md                  Short add-on-store introduction
  DOCS.md                    Add-on documentation shown by Home Assistant
  CHANGELOG.md               Release notes for the add-on package
  translations/en.yaml       English labels/descriptions for options and ports
```

## Actual install and runtime flow

1. Home Assistant discovers this repository through root `repository.yaml` and discovers the add-on through `obsidian/config.yaml`.
2. Because `obsidian/config.yaml` contains `image: "lscr.io/linuxserver/obsidian"`, the Supervisor pulls `lscr.io/linuxserver/obsidian:1.12.7` rather than building `obsidian/Dockerfile` locally.
3. The Supervisor starts the upstream image with:
   - ports `3000/tcp` and `3001/tcp` exposed on the same-numbered host ports by default;
   - `PUID=0` and `PGID=0` static environment variables;
   - the host/system timezone in the standard `TZ` environment variable;
   - `/share` mounted read-write, `/ssl` mounted read-only, add-on configuration storage requested through the legacy `addon_config` mapping, and private add-on storage always available at `/data`.
4. The upstream image's own init system starts Obsidian and its browser-streamed desktop. `init: false` is set because the upstream image has its own init.
5. The user's `TZ`, `CUSTOM_USER`, and `PASSWORD` options are validated and written to `/data/options.json`, but no running code reads that file in the current normal installation path. `legacy` is absent and defaults to false, so the Supervisor does not pass the top-level options through as container environment variables either.

### Critical implementation mismatch

The local wrapper is currently inert:

- `image` in `config.yaml` means the local `Dockerfile` is not built by the Supervisor.
- Therefore `run.sh` does not execute and cannot export `TZ`, `CUSTOM_USER`, or `PASSWORD` from `/data/options.json`.
- Because `legacy` is not set, the direct upstream image also does not receive those options as environment variables.
- Even if the image were built locally, the `Dockerfile` copies `run.sh` but does not declare a `CMD` or otherwise invoke it, so the wrapper is incomplete as written.
- Consequently, the UI fields for username/password do not currently guarantee authentication, and the custom timezone option does not control the container timezone. Treat the interface as unauthenticated until fixed and verified.

Do not describe `run.sh` as operational unless this design is corrected and live-tested.

## Implemented vs partial vs absent

### Implemented by the current configuration

- Home Assistant repository metadata and one discoverable add-on definition.
- Direct use of the upstream LinuxServer.io Obsidian image at the configured version tag.
- amd64-only availability.
- Automatic startup at boot by default.
- Direct host-port web access on `3000` (HTTP) and `3001` (HTTPS/self-signed).
- Read-write `/share`, read-only `/ssl`, add-on config storage mapping, private `/data` storage.
- Cold backup mode.
- English option and port descriptions.

### Partial, broken, or unverified

- Authentication options exist in the UI but are not wired into the pulled image.
- The custom timezone option exists but is not wired into the pulled image; the Supervisor's system timezone is what the container receives as `TZ`.
- `Dockerfile` and `run.sh` represent an intended wrapper design but are inactive and incomplete.
- Persistence is intended through `/data` and the add-on config mapping aligned with `/config`, but no live restart/update/backup validation is recorded in the repository.
- `addon_config` is a legacy mapping name. Current Supervisor documentation treats it as an alias for the add-on public config mapping, but behavior should still be verified on the target Home Assistant version before relying on it.
- There is no `webui` key, so the Supervisor is not given an explicit Open Web UI URL even though ports are exposed.
- Only the `amd64` architecture is enabled, although the upstream image may publish additional architectures.
- No license file exists even though an earlier root README claimed MIT.

### Absent / non-goals unless explicitly requested

- No test suite, CI, lint configuration, packaging automation, release automation, or dependency update automation.
- No Home Assistant ingress integration.
- No vault creation, import/export, migration, sync, Git integration, or backup-management features beyond normal Supervisor add-on backup behavior.
- No standalone Docker Compose or non-Home-Assistant runtime path.
- No multi-user access control, reverse proxy, SSO, or hardened remote-access gateway.
- No bundled vault or note content, and none should be added.

## Build, test, run, and verification

There is no normal local build/test workflow that faithfully represents a Home Assistant Supervisor install.

Cheap static checks that are safe to run:

```bash
bash -n obsidian/run.sh
git diff --check
```

`bash -n` only checks shell syntax; it does not make the inert wrapper operational. A local Docker build of `obsidian/` is not equivalent to Supervisor behavior because the Supervisor pulls the upstream image directly when `image` is set.

Meaningful verification requires a disposable amd64 Home Assistant OS test instance:

1. Add the repository URL and install the add-on.
2. Confirm which image/tag the Supervisor actually pulled.
3. Confirm the mounted paths and environment without printing or copying secret values.
4. Test HTTP/HTTPS reachability and whether authentication is actually requested.
5. Create disposable test notes in candidate vault locations, then verify persistence across add-on restart and container recreation/update.
6. Verify cold backup and restore behavior with disposable data only.
7. Inspect add-on logs for upstream image errors and resource problems.

Do not use real/private vault contents for verification unless the user explicitly asks and understands the privacy implications.

## Conventions and constraints for agents

- Documentation must distinguish the actual direct-image behavior from the intended wrapper behavior. Do not repeat stale claims that optional authentication currently works.
- Do not fix the authentication/runtime mismatch as a side effect of documentation work. Changing `image`, `legacy`, the `Dockerfile`, `run.sh`, or startup behavior is a runtime behavior change and requires explicit user approval.
- If asked to repair the wrapper design, first decide with the user between:
  - a thin passthrough add-on that configures the upstream image directly (for example through appropriate Supervisor-supported mechanisms), or
  - a true locally built wrapper image with a working entrypoint/startup path.
  Then validate on a live HAOS test system.
- If changing versions, keep `obsidian/config.yaml` and `obsidian/CHANGELOG.md` consistent and verify that the upstream image tag exists. Do not assume the Obsidian application version and LinuxServer.io image tag are interchangeable without checking.
- If changing supported architectures, verify both the upstream image manifest and the Home Assistant `arch` values.
- Do not add heavy tooling, a test harness, CI, or release automation without user sign-off; this is intentionally a tiny packaging repository.
- Do not commit generated containers, backups, vaults, note exports, crash dumps, or runtime data.
- Do not commit or push as part of routine edits unless the user explicitly requests it; repository synchronization is managed centrally in the parent workspace.

## Operational, security, and privacy notes

- The current interface should be treated as unauthenticated. Never recommend exposing ports `3000`/`3001` to the internet or an untrusted LAN.
- Port `3000` is plain HTTP. Port `3001` uses HTTPS with a self-signed certificate, so browser certificate warnings are expected.
- Even when upstream basic auth is correctly wired, it is only casual protection and not a replacement for strong network-level authentication.
- The configuration forces `PUID=0` and `PGID=0`; treat the desktop container as a high-impact compromise target and do not broaden its privileges or host access casually.
- Vaults may contain private notes, credentials, medical details, or operational information. Never read, quote, copy, or commit user note content unless explicitly instructed for a narrow troubleshooting purpose.
- A password entered in add-on options is sensitive even if currently unused. Never print or commit its value.
- Home Assistant backups may contain vault contents if the vault is in add-on-managed storage. Treat backup artifacts as sensitive.
- This packaging does not configure cloud sync, but Obsidian plugins or user settings inside the container may make network requests. Do not claim all runtime traffic remains local once a user configures sync or plugins.
- Public documentation should use generic placeholders such as `<home-assistant-host>` and must not include exact private hostnames, IP addresses, tailnet details, credentials, or note contents.

## Agent quick reference

| Task | Where |
|------|-------|
| Change add-on metadata/options/ports/mounts | `obsidian/config.yaml` |
| Change store-facing documentation | `obsidian/DOCS.md`, `obsidian/README.md` |
| Change root human documentation | `README.md` |
| Investigate intended wrapper behavior | `obsidian/Dockerfile`, `obsidian/run.sh` |
| Change option labels/descriptions | `obsidian/translations/en.yaml` |
| Record a release/version change | `obsidian/CHANGELOG.md` |
| Verify static shell syntax | `bash -n obsidian/run.sh` |
