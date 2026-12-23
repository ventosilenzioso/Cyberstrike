#!/usr/bin/env bash
# Instal CyberStrike (sekali saja), lalu jalankan Web UI di port 8080.
#
#   ./start.sh                  # hanya bisa diakses dari mesin ini
#   HOST=0.0.0.0 ./start.sh     # bisa diakses dari jaringan (VPS/LAN)
#   PORT=9000 ./start.sh        # ganti port
#   UPDATE=1 ./start.sh         # perbarui ke versi terbaru

set -eo pipefail

PORT="${PORT:-8080}"
HOST="${HOST:-127.0.0.1}"
APP_DIR="${APP_DIR:-$HOME/.cyberstrike-app}"
BIN="$APP_DIR/bin/cyberstrike"
NVM_VERSION="v0.40.3"

log() { printf '\033[1;32m[*]\033[0m %s\n' "$*"; }
die() { printf '\033[1;31m[!]\033[0m %s\n' "$*" >&2; exit 1; }

mkdir -p "$APP_DIR"

# 1. Node.js (dipasang lewat nvm kalau belum ada atau terlalu lama)
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
if [ -s "$NVM_DIR/nvm.sh" ]; then . "$NVM_DIR/nvm.sh"; fi

node_ok() {
  command -v node >/dev/null 2>&1 && command -v npm >/dev/null 2>&1 &&
    [ "$(node -p 'process.versions.node.split(".")[0]')" -ge 18 ]
}

if ! node_ok; then
  command -v curl >/dev/null 2>&1 || die "curl belum ada. Pasang dulu: sudo apt install -y curl"
  log "Memasang Node.js LTS lewat nvm..."
  curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/$NVM_VERSION/install.sh" | bash
  . "$NVM_DIR/nvm.sh"
  nvm install --lts
  node_ok || die "Instalasi Node.js gagal."
fi

# 2. CyberStrike (dipasang di folder sendiri, tanpa sudo)
if [ ! -x "$BIN" ] || [ "${UPDATE:-0}" = "1" ]; then
  log "Memasang CyberStrike..."
  npm install -g --prefix "$APP_DIR" @cyberstrike-io/cyberstrike@latest
fi
[ -x "$BIN" ] || die "Binary tidak ditemukan di $BIN"

# 3. Password web (default: Kevin)
export CYBERSTRIKE_SERVER_PASSWORD="${CYBERSTRIKE_SERVER_PASSWORD:-Kevin}"

# 4. Cek port
if (exec 3<>"/dev/tcp/127.0.0.1/$PORT") 2>/dev/null; then
  die "Port $PORT sudah dipakai. Coba: PORT=8081 ./start.sh"
fi

# 5. Jalankan
log "URL      : http://$HOST:$PORT"
log "Username : ${CYBERSTRIKE_SERVER_USERNAME:-cyberstrike}"
log "Password : Kevin (kecuali Anda set sendiri)"
exec "$BIN" web --hostname "$HOST" --port "$PORT"
