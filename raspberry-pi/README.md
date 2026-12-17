# ARTEX on Raspberry Pi OS

This adds a Raspberry Pi OS desktop launcher for the existing self-hosted ARTEX stack. It does not replace the ARTEX server or package PostgreSQL and the worker containers into a desktop binary.

## Supported setup

- Raspberry Pi OS 64-bit (Bookworm or newer)
- Raspberry Pi 4 or 5 recommended
- Docker Engine, Docker Compose v2 and buildx
- At least 4 GB RAM recommended; 8 GB is preferable for local workloads

Install the normal ARTEX Docker prerequisites and clone this repository. From the checkout:

```bash
cp .env.example .env
# Edit .env: set POSTGRES_PASSWORD and ARTEX_RUNNER_TOKEN (use: openssl rand -hex 32)
bash scripts/install-raspberry-pi-app.sh
```

The launcher appears in the desktop application menu as **ARTEX**. On first launch it builds the server, runner, worker and egress-proxy images, starts the Compose stack, and opens the local console at http://127.0.0.1:8787.

## Android companion

The Android project in `android/` is a lightweight WebView client. It connects to an ARTEX server already running on the phone or another host. It does not embed PostgreSQL, Docker, or the ARTEX worker runtime. Configure the server address on first launch. Prefer HTTPS outside a trusted local network.

## Security

ARTEX is an authorized-security-testing platform. Only use it against systems you own or are explicitly authorized to assess. Keep the console bound to loopback unless you deliberately configure protected remote access. Do not expose port 8787 directly to the public internet.
