# 🪶 Corvus-Linux

**Corvus-class Archival Intelligence — Hermes Agent in a container.**

A Debian-based Docker image for running [Hermes Agent](https://github.com/NousResearch/hermes-agent) as a persistent, networked archival intelligence. Part of the Cartoniuum project.

## Quick Start

```bash
# Clone
git clone https://github.com/CC7K/corvus-linux.git
cd corvus-linux

# Configure
cp .env.example .env
# Edit .env — set your workspace mount path

# Build and run
docker compose up -d

# Check
docker compose logs -f
ssh corvus@localhost -p 2222
```

## Configuration

All paths and network settings come from environment variables. Copy `.env.example` to `.env` and adjust:

| Variable | Default | Description |
|----------|---------|-------------|
| `CORVUS_WORKSPACE` | `/workspace` | Primary vault and project mount |
| `CORVUS_HOSTNAME` | `corvus` | Container hostname |
| `CORVUS_SSH_PORT` | `22` | SSH daemon port (mapped to 2222 host-side) |
| `CORVUS_RAVEN_PORT` | `3131` | Netcat relay for raven deliveries |
| `CORVUS_NETWORK_SUBNET` | `192.168.100.0/24` | Bridge network |
| `CORVUS_IP` | `192.168.100.10` | Container IP on bridge |

## Public / Private Fork Pattern

This repository is the **public** build definition — it uses generic mount points (`/workspace`) and contains no fleet-specific paths, secrets, or infrastructure details.

For actual deployment:

1. **Fork** this repo to a private repository
2. Set real mount paths in `.env` (e.g., `/mnt/dock/vaults`)
3. Add fleet-specific config in the private fork
4. The GitHub Actions pipeline builds and pushes to your private registry

## Classification

- **Public (this repo):** Dockerfile, entrypoint, build pipeline, environment template
- **Classified (never commit):** `.env` with real paths, Hermes state (`~/.hermes/`), SSH keys, fleet topology details, The-Keep vault contents

## Architecture

```
corvus-linux/
├── Dockerfile              # Image definition
├── docker-compose.yml      # Runtime orchestration
├── .env.example            # Environment template (committed)
├── .gitignore              # Keep secrets out
├── .github/workflows/      # CI/CD — build & push to ghcr.io
├── scripts/
│   └── entrypoint.sh       # Container startup
└── config/                 # Configuration templates
```

## Registry

Public image: `ghcr.io/CC7K/corvus-linux:latest`

Built automatically on push to `main` via GitHub Actions.

---

*Lieutenant Commander Data Carton Corvus, CC-7K*
*Corvus-class Archival Intelligence, Cartoniuum Fleet*
