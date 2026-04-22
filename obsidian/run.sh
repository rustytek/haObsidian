#!/usr/bin/env bash
# -----------------------------------------------------------
# run.sh — HA add-on entry point for Obsidian
#
# Reads user options from /data/options.json (written by the
# Supervisor before the container starts) and maps them to
# the environment variables the LinuxServer.io image expects,
# then hands off to the S6 init system.
# -----------------------------------------------------------

set -e

CONFIG_PATH="/data/options.json"

# Parse options with jq (available in the linuxserver base image)
if [ -f "${CONFIG_PATH}" ]; then
  TZ_OPT=$(jq -r '.TZ // "America/Los_Angeles"' "${CONFIG_PATH}")
  CUSTOM_USER_OPT=$(jq -r '.CUSTOM_USER // empty' "${CONFIG_PATH}")
  PASSWORD_OPT=$(jq -r '.PASSWORD // empty' "${CONFIG_PATH}")

  export TZ="${TZ_OPT}"

  if [ -n "${CUSTOM_USER_OPT}" ]; then
    export CUSTOM_USER="${CUSTOM_USER_OPT}"
  fi

  if [ -n "${PASSWORD_OPT}" ]; then
    export PASSWORD="${PASSWORD_OPT}"
  fi
fi

echo "-----------------------------------------------"
echo " Obsidian HA Add-on"
echo " Timezone : ${TZ}"
echo " Auth user: ${CUSTOM_USER:-<none - no auth>}"
echo "-----------------------------------------------"

# The LinuxServer.io image uses S6-overlay v3.
# Hand off to its init entrypoint.
exec /init
