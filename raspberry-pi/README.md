# ARTEX on Raspberry Pi OS

This installs ARTEX as a desktop application on Raspberry Pi OS 64-bit. ARTEX runs its server, database, runner, worker and egress-proxy services in Docker containers; the desktop icon starts the local web console.

## Supported setup

- Raspberry Pi OS 64-bit (Bookworm or newer)
- Raspberry Pi 4 or 5 recommended
- 4 GB RAM minimum recommended; 8 GB is preferable
- Internet access for installing packages and building the ARM64 containers

## One-command installation

Open Terminal on the Raspberry Pi desktop and run this as your normal user (do not add `sudo` to the command):

```bash
curl -fsSL https://raw.githubusercontent.com/KRAN-K/ARTEX/feature/android-apk-raspberry-pi-app/scripts/install-raspberry-pi-os.sh -o /tmp/install-artex-pi.sh
bash /tmp/install-artex-pi.sh
```

The installer installs Git, Docker Engine and Docker Compose v2, enables Docker, clones the ARTEX source, and adds **ARTEX** to the Raspberry Pi OS application menu. If it adds your account to the Docker group, log out and back in, then run the two commands above again.

## First launch

1. Open **ARTEX** from the Raspberry Pi application menu.
2. On first launch, the launcher creates `~/.local/share/artex/.env` and opens it for configuration.
3. Set a strong `POSTGRES_PASSWORD` and `ARTEX_RUNNER_TOKEN` (generate a token with `openssl rand -hex 32`).
4. Save the file, close the editor, and launch **ARTEX** again.
5. The first start builds the ARM64 server, runner, worker and egress-proxy images, starts the services, and opens the console at http://127.0.0.1:8787.

The initial image build can take a while on a Pi. Keep the Pi powered on and connected to the network until it completes.

## Updating

Run the installer command again. It fetches the latest changes from the installer branch and refreshes the desktop launcher. Back up your ARTEX data before major updates.

## Troubleshooting

- **Docker permission denied:** log out of Raspberry Pi OS and back in after the installer adds your account to the `docker` group.
- **Docker Compose missing:** run `docker compose version`; the installer installs the Compose v2 package.
- **Console does not open:** check service status with `cd ~/.local/share/artex && docker compose ps`, and inspect logs with `docker compose logs --tail=100`.
- **Configuration:** edit `~/.local/share/artex/.env`, then restart with `cd ~/.local/share/artex && docker compose up -d`.

## Android companion

The Android project in `android/` is a lightweight WebView client. It connects to an ARTEX server already running on the phone or another host. It does not embed PostgreSQL, Docker, or the ARTEX worker runtime. Prefer HTTPS outside a trusted local network.

## Security

ARTEX is intended for authorized security testing only. Only use it against systems you own or are explicitly authorized to assess. Keep the console bound to loopback unless you deliberately configure protected remote access. Do not expose port 8787 directly to the public internet.
