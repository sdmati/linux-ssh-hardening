#!/usr/bin/env bash
set -euo pipefail

echo "=== 1. Validating sshd configuration syntax ==="
sudo sshd -t
echo "Syntax OK."

echo ""
echo "=== 2. Active cryptographic algorithms ==="
sudo sshd -T | grep -E '^(kexalgorithms|ciphers|macs|hostkeyalgorithms|pubkeyacceptedalgorithms)'

echo ""
echo "=== 3. Effective policy evaluation per user (sshd -T -C) ==="
for user in solvroadmin ssh-ip-test ssh-x11-test ryhu; do
  echo "--- User: ${user} (from 192.168.174.229) ---"
  sudo sshd -T -C "user=${user},host=localhost,addr=192.168.174.229" \
    | grep -E '^(allowgroups|passwordauthentication|allowtcpforwarding|gatewayports|x11forwarding)' || true
done

if command -v ssh-audit >/dev/null 2>&1; then
  echo ""
  echo "=== 4. Running ssh-audit against localhost:6767 ==="
  ssh-audit -p 6767 127.0.0.1
fi
