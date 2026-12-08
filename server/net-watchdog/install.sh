#!/bin/sh
# Install the network watchdog (see net-watchdog for why).
# Usage: sudo ./install.sh [interface]   (default: the current default-route interface)
set -eu
cd "$(dirname "$0")"

[ "$(id -u)" -eq 0 ] || { echo "run as root (sudo $0)" >&2; exit 1; }
systemctl is-active --quiet systemd-networkd || {
  echo "systemd-networkd is not active here; this watchdog is only for networkd hosts" >&2; exit 1; }

IF=${1:-$(ip -4 route show default | awk '{for (i = 1; i < NF; i++) if ($i == "dev") { print $(i+1); exit }}')}
[ -n "$IF" ] && ip link show "$IF" >/dev/null 2>&1 || { echo "interface '$IF' not found" >&2; exit 1; }

install -m 755 net-watchdog /usr/local/sbin/net-watchdog
install -m 644 net-watchdog.service net-watchdog.timer /etc/systemd/system/
echo "NET_WATCHDOG_IF=$IF" > /etc/default/net-watchdog

systemctl daemon-reload
systemctl enable --now net-watchdog.timer
systemctl start net-watchdog.service
echo "net-watchdog installed for $IF: $(systemctl show net-watchdog.service -p Result --value)"
systemctl list-timers net-watchdog.timer --no-pager
