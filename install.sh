#!/bin/bash
set -euo pipefail

DP0="$(dirname "$0")"

if [ "$(id -u)" -ne 0 ]; then
    echo "Run with sudo: sudo $0" >&2
    exit 1
fi

# prereqs
# needed for `hcitool cmd` and `unbuffer`
sudo dnf install -y bluez-deprecated expect

sudo cp -f "$DP0/bt-a2dp-fix.sh" /usr/local/bin/
sudo chmod +x /usr/local/bin/bt-a2dp-fix.sh

sudo cp -f "$DP0/bt-a2dp-fix.service" /etc/systemd/system/bt-a2dp-fix.service
sudo systemctl daemon-reload
sudo systemctl enable --now bt-a2dp-fix.service

# also fix bt audio latency
sudo mkdir -p "/etc/wireplumber/wireplumber.conf.d"
sudo cp -f "$DP0/50-bt-latency.conf" /etc/wireplumber/wireplumber.conf.d/
sudo -u "$SUDO_USER" XDG_RUNTIME_DIR="/run/user/$(id -u "$SUDO_USER")" systemctl --user restart wireplumber

