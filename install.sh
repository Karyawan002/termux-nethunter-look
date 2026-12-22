#!/data/data/com.termux/files/usr/bin/bash
# Installer satu perintah untuk Termux NetHunter Look.
set -eu

REPO_RAW="https://raw.githubusercontent.com/Karyawan002/termux-nethunter-look/main"
TARGET="$HOME/termux-nethunter-look.sh"

echo "Mengunduh Termux NetHunter Look..."
if command -v curl >/dev/null 2>&1; then
  curl -fsSL "$REPO_RAW/termux-nethunter-look.sh" -o "$TARGET"
elif command -v wget >/dev/null 2>&1; then
  wget -qO "$TARGET" "$REPO_RAW/termux-nethunter-look.sh"
else
  echo "curl/wget belum ada. Memasang curl dulu..."
  pkg install -y curl
  curl -fsSL "$REPO_RAW/termux-nethunter-look.sh" -o "$TARGET"
fi

chmod +x "$TARGET"
bash "$TARGET"
