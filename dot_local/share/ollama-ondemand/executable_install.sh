#!/bin/sh
# Run with sudo to switch ollama.service to 0 MiB idle socket activation.
set -eu

if ! command -v ollama >/dev/null 2>&1 || [ ! -f /usr/lib/systemd/system/ollama.service ]; then
    echo "ollama is not installed yet. Install it first (e.g. sudo pacman -S ollama), then re-run this script." >&2
    exit 1
fi

DIR="$(cd "$(dirname "$0")" && pwd)"

mkdir -p /etc/systemd/system/ollama.service.d
cp "$DIR/override.conf" /etc/systemd/system/ollama.service.d/ondemand.conf
cp "$DIR/ollama.socket" /etc/systemd/system/ollama.socket
cp "$DIR/ollama-proxy.service" /etc/systemd/system/ollama-proxy.service

systemctl daemon-reload
systemctl disable --now ollama.service
systemctl enable --now ollama.socket
echo "Done: ollama is now socket-activated on 127.0.0.1:11434 (stops after 10m idle)."
