#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT/sisabaik-api"

if [ ! -f .env ]; then
  echo "File sisabaik-api/.env belum ada. Salin dari .env.example lalu isi nilainya."
  exit 1
fi

echo "=== SisaBaik ==="
read -r -p "Port SisaBaik (default 3000): " PORT_INPUT
PORT="${PORT_INPUT:-3000}"

read -r -p "Pakai localtunnel? (y/n, default n): " PAKAI_TUNNEL
PAKAI_TUNNEL="${PAKAI_TUNNEL:-n}"

SUBDOMAIN=""
if [ "$PAKAI_TUNNEL" = "y" ] || [ "$PAKAI_TUNNEL" = "Y" ]; then
  read -r -p "Subdomain localtunnel (kosong = acak): " SUBDOMAIN
fi

cleanup() {
  echo ""
  echo "Menghentikan SisaBaik..."
  if [ -n "${SERVER_PID:-}" ]; then
    kill "$SERVER_PID" 2>/dev/null || true
    wait "$SERVER_PID" 2>/dev/null || true
  fi
}
trap cleanup EXIT INT TERM

echo ""
echo "==> Membangun frontend SisaBaik..."
npm run build

echo ""
echo "==> Menjalankan SisaBaik di http://127.0.0.1:${PORT}/#/"
PORT="$PORT" npm run start:local &
SERVER_PID=$!

sleep 3
if ! kill -0 "$SERVER_PID" 2>/dev/null; then
  echo "Server gagal jalan. Periksa error di atas."
  exit 1
fi

if [ "$PAKAI_TUNNEL" = "y" ] || [ "$PAKAI_TUNNEL" = "Y" ]; then
  ARGS=(--port "$PORT")
  if [ -n "$SUBDOMAIN" ]; then
    ARGS+=(--subdomain "$SUBDOMAIN")
  fi

  echo ""
  echo "==> Membuka localtunnel..."
  echo "    Jika device lain diminta password, gunakan IP publik dari: https://loca.lt/mytunnelpassword"
  echo ""
  npx --yes localtunnel "${ARGS[@]}"
else
  echo ""
  echo "SisaBaik berjalan. Tekan CTRL+C untuk berhenti."
  wait "$SERVER_PID"
fi
