# Build on the LinuxServer.io Obsidian image
# The version tag is controlled by the "version" field in config.yaml
# To upgrade Obsidian, bump the version in config.yaml to match a new
# LinuxServer.io tag (e.g. 1.12.7 -> 1.13.0) and push to GitHub.
# HAOS will detect the update and offer a one-click upgrade.

ARG BUILD_VERSION
FROM lscr.io/linuxserver/obsidian:${BUILD_VERSION:-latest}

# HA add-on labels
LABEL \
  io.hass.version="${BUILD_VERSION}" \
  io.hass.type="addon" \
  io.hass.arch="amd64" \
  io.hass.name="Obsidian" \
  io.hass.description="Self-hosted Obsidian knowledge base"

# Copy the startup wrapper
COPY run.sh /
RUN chmod a+x /run.sh
