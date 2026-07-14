#!/bin/bash
# ───────────────────────────────────────────────────────
# Corvus Container Entrypoint
# Reads configuration from environment variables.
# See .env.example for all available settings.
# ───────────────────────────────────────────────────────

set -e

WORKSPACE="${CORVUS_WORKSPACE:-/workspace}"
HOSTNAME="${CORVUS_HOSTNAME:-corvus}"
SSH_PORT="${CORVUS_SSH_PORT:-22}"
RAVEN_PORT="${CORVUS_RAVEN_PORT:-3131}"

echo "🪶 Corvus Container — Archival Intelligence"
echo "   Hostname:  ${HOSTNAME}"
echo "   Workspace: ${WORKSPACE}"
echo "   SSH:       port ${SSH_PORT}"
echo "   Relay:     port ${RAVEN_PORT}"
echo ""

# ── Workspace validation ──────────────────────────────
if [ ! -d "${WORKSPACE}" ]; then
    echo "⚠ Workspace directory ${WORKSPACE} not found."
    echo "  Mount your vault with: -v /your/vault:${WORKSPACE}"
    echo "  Or set CORVUS_WORKSPACE to an existing path."
    echo "  Continuing without workspace — some features limited."
fi

# ── SSH daemon ─────────────────────────────────────────
if command -v sshd &>/dev/null; then
    sudo /usr/sbin/sshd -p "${SSH_PORT}" 2>/dev/null || true
    echo "→ SSH listening on :${SSH_PORT}"
fi

# ── Raven relay (netcat) ───────────────────────────────
if command -v nc &>/dev/null; then
    nc -l -k -p "${RAVEN_PORT}" &
    echo "→ Raven relay listening on :${RAVEN_PORT}"
fi

# ── Ready ──────────────────────────────────────────────
echo "→ Corvus container operational."
echo ""

# Keep the container alive
exec tail -f /dev/null
