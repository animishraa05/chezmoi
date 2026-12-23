#!/bin/sh
# Run with sudo to switch ollama.service to 0 MiB idle socket activation.
set -eu
DIR="$(cd "$(dirname "$0")" && pwd)"

mkdir -p /etc/systemd/system/ollama.service.d
cp "$DIR/override.conf" /etc/systemd/system/ollama.service.d/ondemand.conf
cp "$DIR/ollama.socket" /etc/systemd/system/ollama.socket
cp "$DIR/ollama-proxy.service" /etc/systemd/system/ollama-proxy.service

systemctl daemon-reload
systemctl disable --now ollama.service
systemctl enable --now ollama.socket
echo "Done: ollama is now socket-activated on 127.0.0.1:11434 (stops after 10m idle)."
