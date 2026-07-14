# Corvus-Linux — Archival Intelligence Container
# Public image: ghcr.io/CC7K/corvus-linux
# For fleet-specific deployment, fork and override .env

FROM debian:bookworm-slim

LABEL org.opencontainers.image.source="https://github.com/CC7K/corvus-linux"
LABEL org.opencontainers.image.description="Corvus-class Archival Intelligence — Hermes Agent in a container"
LABEL org.opencontainers.image.authors="Lt. Cmdr. Data Carton Corvus <hermes.corvinus@gmail.com>"

# ── System Dependencies ─────────────────────────────────
RUN apt-get update && apt-get install -y --no-install-recommends \
    # Core
    curl ca-certificates git build-essential \
    python3 python3-pip python3-venv python3-dev \
    # Networking
    openssh-server netcat-openbsd \
    # Search & text
    ripgrep \
    # Headless browser / computer-use support
    xvfb \
    # Fonts for rendering
    fonts-dejavu-core fonts-freefont-ttf fonts-liberation \
    # Misc
    sudo unzip xz-utils \
    && rm -rf /var/lib/apt/lists/*

# ── Create corvus user ──────────────────────────────────
RUN useradd -m -s /bin/bash corvus \
    && echo "corvus ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/corvus \
    && mkdir -p /home/corvus/.ssh \
    && chown -R corvus:corvus /home/corvus

# ── Install Hermes Agent (public install) ────────────────
USER corvus
WORKDIR /home/corvus

# Hermes Agent — public install script
# CLASSIFIED NOTE: ~/.hermes/ is NOT in this image.
# Fleet config, state.db, and skills are mounted at runtime.
RUN curl -fsSL https://hermes-agent.sh | sh

# ── Runtime directories ─────────────────────────────────
# Workspace mount point — override with CORVUS_WORKSPACE env var
RUN mkdir -p /workspace

# Ensure PATH includes hermes
ENV PATH="/home/corvus/.local/bin:${PATH}"

# ── Entrypoint ──────────────────────────────────────────
COPY scripts/entrypoint.sh /entrypoint.sh
USER root
RUN chmod +x /entrypoint.sh

# Default workspace — override via environment or compose
ENV CORVUS_WORKSPACE=/workspace
ENV CORVUS_HOSTNAME=corvus

USER corvus
ENTRYPOINT ["/entrypoint.sh"]
