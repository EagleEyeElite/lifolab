# "Living the Forest Lab" Website

## Getting Started

Follow these steps to set up the project environment.

```bash
    cp .env.example .env
    docker compose up -d --build && docker compose logs -f wp-setup
```
Wait until the setup is done.

The wordPress CMS can be accessed via `http://localhost:8080/wp-admin` with 
the default credentials username:`admin` and password:`pw`.

### WP CLI
You can interact with the wordPress instance via wpcli.
```bash
    # change admin display name:
    docker compose run --rm wpcli wp user update admin --display_name="newDisplayName"
    # development/ debugging examples, also enables public introspection
    docker compose run --rm wpcli wp config set GRAPHQL_DEBUG true --raw
```

### Clean up
Use with caution - reset everything with:
```bash
  docker compose down --volumes --remove-orphans && docker compose up -d --build && docker compose logs -f wp-setup
```

## Server setup

Two safeguards keep the production VPS (4 GB RAM, no swap) reachable. They
exist because of an outage: on 2026-11-27 a scanner burst exhausted the host's
memory, the host stalled for 25 minutes, and systemd-networkd gave up on the
network interface for good. The site was offline for 11 days although the
server kept running.

- **Memory limits** per container in `docker-compose.yml` and
  `swagConfig/docker-compose.yml` (2.5 GB in total). A container that runs away
  is OOM-killed and restarted by Docker instead of stalling the whole host.
  Adjust them if the server has a different amount of RAM.
- **Network watchdog** (`server/net-watchdog/`): a systemd timer that checks the
  uplink every minute and runs `networkctl reconfigure` (then restarts
  systemd-networkd) if it lost its address or route. It is host-level, so install
  it once per server (only for hosts that use systemd-networkd, e.g. Ubuntu):
  ```bash
  sudo server/net-watchdog/install.sh   # interface defaults to the default route's
  ```
  Repairs are logged: `sudo journalctl -t net-watchdog`.

## Backups

The state of wordPress cms site is stored in docker volumes (defined in docker-services/docker-compose.yml).

Backups are managed by the UpdraftPlus plugin.
You can upload the backup files automatically to your cloud storage or download them locally.

