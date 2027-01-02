<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/bloodwarden-dark.svg">
    <img alt="bloodwarden" src="assets/bloodwarden-light.svg" width="400">
  </picture>

**A minimal Bitwarden-compatible password manager backend written in [Blood](https://github.com/anomalyco/blood).**

[Install](#install) · [Quick start](#quick-start) · [CLI](#cli) · [Database](#database) · [systemd](#run-as-a-user-service)

</div>

> [!WARNING]
> **Blood's crypto and TLS packages are pre-alpha and unaudited.**
> Use `bloodwarden` for personal or local setups, not as a multi-user production server.

Self-host the Bitwarden browser extension without a web UI, an admin panel, or a reverse proxy. `bloodwarden` compiles to a single ~7 MB native binary (`blwd`) that exposes the API endpoints the extension expects and handles accounts, certs, and storage from the command line.

- **Extension-compatible API.** Login, token refresh, vault sync, ciphers, folders, bulk trash/restore/archive, passkey storage (`login.fido2Credentials`), and TOTP 2FA.
- **Built-in TLS 1.3.** Pure-Blood TLS with automatic local CA and `localhost` certificate provisioning on first run.
- **Automatic Chrome trust.** Uses `mkcert`-style NSS installation via `certutil` (no `sudo`) with `blwd trust` and `blwd untrust`.
- **SQLite or PostgreSQL.** Defaults to `~/.local/share/bloodwarden/blwd.db`. Pass a file path, a `file:` URI, or a `postgres://` URL via `--db`.
- **CLI-only account management.** Create, list, delete, and reset passwords with `blwd user`. Public registration is disabled.
- **Favicon redirects.** Serves `GET /icons/<host>/icon.png` as a cached `302` redirect to `icons.bitwarden.net`.
- **Structured logging.** Filter terminal output with `--log-lvl=DBG|WARN|ERR`.

## Install

Requirements:

- [Blood](https://github.com/anomalyco/blood) `0.0.30` (with Clang 16+)
- `openssl` — used once during `blwd user create` to generate an RSA-2048 keypair
- `certutil` (optional, from the `nss` package) — for automatic Chrome/NSS trust on Linux

Build from source:

```sh
cd apps/bloodwarden && blood build -o ../../blwd
```

Install to your `PATH` (optional):

```sh
cp ./blwd ~/.local/bin/blwd
```

## Quick start

```sh
./blwd user create --email you@example.com --password "your-master-password" --name "You"
./blwd serve
```

On first run, `blwd` generates `ca.pem`, `cert.pem`, and `key.pem` under `~/.local/share/bloodwarden/certs/` and trusts the CA in Chrome's NSS database if `certutil` is installed. Restart Chrome once if it was already open.

In the Bitwarden browser extension, select **Self-hosted**, set **Server URL** to `https://localhost:16661`, and sign in.

## CLI

```sh
blwd serve [options]
blwd trust [--cert-dir DIR]
blwd untrust
blwd user create --email EMAIL --password PASSWORD [--name NAME] [--db SPEC]
blwd user list [--db SPEC]
blwd user passwd --email EMAIL --password NEW_PASSWORD [--db SPEC]
blwd user delete --email EMAIL [--db SPEC]
```

### Server flags

| Flag | Default | Description |
|---|---|---|
| `--host` | `127.0.0.1` | IPv4 address to bind |
| `--port` | `16661` | Port to listen on |
| `--domain` | `https://localhost:<port>` | URL advertised in `/api/config` |
| `--db` | `$XDG_DATA_HOME/bloodwarden/blwd.db` | SQLite path, `file:` URI, or `postgres://` URL |
| `--cert-dir` | `$XDG_DATA_HOME/bloodwarden/certs` | Directory for auto-generated `ca.pem`, `cert.pem`, and `key.pem` |
| `--cert` / `--key` | *(auto-generated)* | Use your own TLS certificate and private key |
| `--http` | *(off)* | Serve plain HTTP instead of TLS 1.3 |
| `--log-lvl` | `WARN` | Log level: `DBG`, `WARN`, or `ERR` |

If `XDG_DATA_HOME` is unset, defaults fall back to `~/.local/share/bloodwarden/`.

## Database

```sh
# Default XDG SQLite file
blwd serve

# Custom SQLite path or file: URI
blwd serve --db=/home/user/.bloodwarden/blwd.db
blwd serve --db="file:/home/user/.bloodwarden/blwd.db"

# PostgreSQL
blwd serve --db="postgresql://postgres:postgres@localhost:5432/bloodwarden"
```

## Run as a user service

Save `~/.config/systemd/user/blwd.service`:

```ini
[Unit]
Description=bloodwarden Bitwarden-compatible backend (blwd)
After=network.target

[Service]
Type=simple
ExecStart=%h/.local/bin/blwd serve
Restart=on-failure
RestartSec=3

[Install]
WantedBy=default.target
```

Then enable and check it:

```sh
systemctl --user daemon-reload
systemctl --user enable --now blwd.service
journalctl --user -u blwd.service -f
```

## Development

```sh
blood check
blood test
cd apps/bloodwarden && blood build -o ../../blwd
```
