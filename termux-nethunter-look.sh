#!/data/data/com.termux/files/usr/bin/bash
# Termux NetHunter Look
# Mengubah tampilan Termux menjadi gaya Ubuntu / Debian / Kali NetHunter.
# Tanpa root. Ini hanya tampilan + prompt + banner, bukan kernel NetHunter.
# Opsional: memasang Debian/Ubuntu/Kali asli (userland) via proot-distro.

set -u

TERMUX_HOME="${HOME:-/data/data/com.termux/files/home}"
TERMUX_DIR="$TERMUX_HOME/.termux"
BACKUP_DIR="$TERMUX_HOME/.termux-nethunter-look-backup"
MARKER_START="# >>> termux-nethunter-look >>>"
MARKER_END="# <<< termux-nethunter-look <<<"

say() { printf '%s\n' "$*"; }
ask() {
  local prompt="$1" answer
  printf '%s' "$prompt" >&2
  IFS= read -r answer || answer=""
  printf '%s' "$answer"
}

backup_file() {
  local file="$1"
  if [ -f "$file" ] && [ ! -f "$BACKUP_DIR/$(basename "$file").bak" ]; then
    cp "$file" "$BACKUP_DIR/$(basename "$file").bak"
  fi
}

remove_block() {
  local file="$1"
  [ -f "$file" ] || return 0
  awk -v start="$MARKER_START" -v end="$MARKER_END" '
    $0 == start {skip=1; next}
    $0 == end {skip=0; next}
    !skip {print}
  ' "$file" > "$file.tmp" && mv "$file.tmp" "$file"
}

write_colors() {
  local theme="$1" font_color="${2:-}"
  mkdir -p "$TERMUX_DIR" "$BACKUP_DIR"
  backup_file "$TERMUX_DIR/colors.properties"
  backup_file "$TERMUX_DIR/termux.properties"

  case "$theme" in
    ubuntu)
      cat > "$TERMUX_DIR/colors.properties" <<'EOF'
background: #300A24
foreground: #FFFFFF
cursor: #E95420
color0: #2C001E
color1: #CC0000
color2: #4E9A06
color3: #C4A000
color4: #3465A4
color5: #75507B
color6: #06989A
color7: #D3D7CF
color8: #555753
color9: #EF2929
color10: #8AE234
color11: #FCE94F
color12: #729FCF
color13: #AD7FA8
color14: #34E2E2
color15: #EEEEEC
EOF
      ;;
    debian)
      cat > "$TERMUX_DIR/colors.properties" <<'EOF'
background: #0B0F14
foreground: #E6E6E6
cursor: #D70A53
color0: #1C1C1C
color1: #D70A53
color2: #5FD35F
color3: #FFD75F
color4: #5FAFFF
color5: #AF87FF
color6: #5FD7D7
color7: #D0D0D0
color8: #585858
color9: #FF5F87
color10: #87FF87
color11: #FFFF87
color12: #87AFFF
color13: #D7AFFF
color14: #87FFFF
color15: #FFFFFF
EOF
      ;;
    *)
      # Kali NetHunter style: hitam, hijau neon, aksen biru.
      cat > "$TERMUX_DIR/colors.properties" <<'EOF'
background: #050505
foreground: #EDEDED
cursor: #00FF66
color0: #0A0A0A
color1: #FF3131
color2: #00FF66
color3: #F5E663
color4: #367BF0
color5: #B26BFF
color6: #00E5FF
color7: #D9D9D9
color8: #4D4D4D
color9: #FF6B6B
color10: #5CFF8F
color11: #FFF59D
color12: #6EA8FF
color13: #CE93D8
color14: #6FF3FF
color15: #FFFFFF
EOF
      ;;
  esac

  if [ -n "$font_color" ]; then
    sed -i "s/^foreground:.*/foreground: $font_color/" "$TERMUX_DIR/colors.properties"
    sed -i "s/^cursor:.*/cursor: $font_color/" "$TERMUX_DIR/colors.properties"
  fi

  # Extra keys gaya desktop Linux + cursor bar.
  # Baris lama extra-keys dihapus dulu agar tidak dobel.
  if [ -f "$TERMUX_DIR/termux.properties" ]; then
    grep -v '^extra-keys' "$TERMUX_DIR/termux.properties" \
      | grep -v '^terminal-cursor-style' \
      | grep -v '^terminal-cursor-blink-rate' > "$TERMUX_DIR/termux.properties.tmp" || true
    mv "$TERMUX_DIR/termux.properties.tmp" "$TERMUX_DIR/termux.properties"
  fi
  cat >> "$TERMUX_DIR/termux.properties" <<'EOF'
terminal-cursor-style = bar
terminal-cursor-blink-rate = 500
extra-keys = [['ESC','/','-','HOME','UP','END','PGUP'],['TAB','CTRL','ALT','LEFT','DOWN','RIGHT','PGDN']]
EOF
}

write_shell_theme() {
  local theme="$1" font_color_code="${2:-}" user_name host_name distro_label prompt_color
  user_name="$(ask 'Nama user di prompt [Jangkung]: ')"
  user_name="${user_name:-Jangkung}"
  host_name="$(ask 'Nama host di prompt [nethunter]: ')"
  host_name="${host_name:-nethunter}"

  case "$theme" in
    ubuntu) distro_label="Ubuntu"; prompt_color="38;5;208" ;;
    debian) distro_label="Debian GNU/Linux"; prompt_color="38;5;161" ;;
    *) distro_label="Kali NetHunter"; prompt_color="38;5;46" ;;
  esac

  [ -n "$font_color_code" ] && prompt_color="$font_color_code"

  mkdir -p "$BACKUP_DIR"
  backup_file "$TERMUX_HOME/.bashrc"
  touch "$TERMUX_HOME/.bashrc"
  remove_block "$TERMUX_HOME/.bashrc"
  rm -f "$TERMUX_HOME/.hushlogin"

  cat >> "$TERMUX_HOME/.bashrc" <<EOF
$MARKER_START
# Tema tampilan $distro_label untuk Termux (tanpa root)
export TERMUX_LOOK_USER="$user_name"
export TERMUX_LOOK_HOST="$host_name"
export TERMUX_LOOK_DISTRO="$distro_label"
export USER="$user_name"
export HOSTNAME="$host_name"
export CLICOLOR=1
export LS_COLORS='di=1;34:ln=1;36:ex=1;32:*.sh=1;32:*.py=1;33:*.zip=1;31:*.tar=1;31:*.gz=1;31'

alias ll='ls -lah --color=auto'
alias la='ls -A --color=auto'
alias l='ls -CF --color=auto'
alias cls='clear'
alias update='pkg update && pkg upgrade'
alias install='pkg install'
alias debian='proot-distro login debian'
alias ubuntu='proot-distro login ubuntu'
alias kali='proot-distro login kali'

__jangkung_prop() {
  if command -v getprop >/dev/null 2>&1; then
    getprop "\$1" 2>/dev/null
  fi
}

__termux_look_banner() {
  if command -v neofetch >/dev/null 2>&1; then
    neofetch --ascii_distro Kali --ascii_colors 2 2 2 2 2 2 --colors 2 7 2 2 2 7 --color_blocks off 2>/dev/null && return 0
  fi
  local model brand android sdk arch soc cores kernel shell_name
  local mem_total_kb mem_avail_kb mem_used_mb mem_total_mb
  local storage battery uptime_s uptime_h uptime_m width i max logo_line info_line

  model="\$(__jangkung_prop ro.product.model)"
  brand="\$(__jangkung_prop ro.product.brand)"
  android="\$(__jangkung_prop ro.build.version.release)"
  sdk="\$(__jangkung_prop ro.build.version.sdk)"
  soc="\$(__jangkung_prop ro.soc.model)"
  [ -z "\$soc" ] && soc="\$(__jangkung_prop ro.hardware)"
  arch="\$(uname -m 2>/dev/null)"
  kernel="\$(uname -r 2>/dev/null)"
  cores="\$(nproc 2>/dev/null || echo '-')"
  shell_name="bash \${BASH_VERSION%%(*}"

  mem_total_kb="\$(awk '/MemTotal/ {print \$2}' /proc/meminfo 2>/dev/null)"
  mem_avail_kb="\$(awk '/MemAvailable/ {print \$2}' /proc/meminfo 2>/dev/null)"
  if [ -n "\$mem_total_kb" ] && [ -n "\$mem_avail_kb" ]; then
    mem_total_mb=\$((mem_total_kb / 1024))
    mem_used_mb=\$(((mem_total_kb - mem_avail_kb) / 1024))
  else
    mem_total_mb="-"; mem_used_mb="-"
  fi

  storage="\$(df -h "\$HOME" 2>/dev/null | awk 'NR==2 {print \$3 " / " \$2 " (" \$5 ")"}')"
  [ -z "\$storage" ] && storage="-"

  battery="-"
  if command -v termux-battery-status >/dev/null 2>&1; then
    battery="\$(termux-battery-status 2>/dev/null | awk -F: '/percentage/ {gsub(/[^0-9]/, "", \$2); print \$2 "%"}')"
    [ -z "\$battery" ] && battery="-"
  fi

  uptime_s="\$(awk '{print int(\$1)}' /proc/uptime 2>/dev/null)"
  if [ -n "\$uptime_s" ]; then
    uptime_h=\$((uptime_s / 3600))
    uptime_m=\$(((uptime_s % 3600) / 60))
  else
    uptime_h="-"; uptime_m="-"
  fi

  local -a logo=(
    '              ██████              '
    '            ██      ██            '
    '          ██    ██    ██          '
    '         █     ████     █         '
    '        █    ██    ██    █        '
    '       █    █        █    █       '
    '      █    █    ██    █    █      '
    '     █    █    ████    █    █     '
    '    █    █    █    █    █    █    '
    '     █    █  █      █  █    █     '
    '      █    ██        ██    █      '
    '       █      ████████      █       '
    '        ██                  ██        '
    '          ██████████████████          '
    '     K A L I   N E T H U N T E R     '
    '              JANGKUNG              '
  )

  local -a info=(
    "\${TERMUX_LOOK_USER}@\${TERMUX_LOOK_HOST}"
    "------------------------------"
    "OS      : Android \${android:-?} (SDK \${sdk:-?})"
    "HP      : \${brand:-?} \${model:-?}"
    "Chipset : \${soc:-?}"
    "CPU     : \$cores core (\$arch)"
    "Kernel  : \$kernel"
    "RAM     : \$mem_used_mb MB / \$mem_total_mb MB"
    "Storage : \$storage"
    "Baterai : \$battery"
    "Uptime  : \${uptime_h}j \${uptime_m}m"
    "Shell   : \$shell_name"
    "Tema    : \$TERMUX_LOOK_DISTRO"
    ""
    "Ketik 'spek' untuk tampil lagi"
    "Ketik: debian | ubuntu | kali"
  )

  width="\${COLUMNS:-0}"
  if [ "\$width" -lt 40 ] 2>/dev/null; then
    width="\$(tput cols 2>/dev/null || echo 80)"
  fi

  printf '\\n'
  if [ "\$width" -ge 86 ]; then
    max=\${#logo[@]}
    [ "\${#info[@]}" -gt "\$max" ] && max=\${#info[@]}
    for ((i=0; i<max; i++)); do
      logo_line="\${logo[i]:-}"
      info_line="\${info[i]:-}"
      printf '\\033[1;${prompt_color}m%-38s\\033[0m %s\\n' "\$logo_line" "\$info_line"
    done
  else
    for logo_line in "\${logo[@]}"; do
      printf '\\033[1;${prompt_color}m%s\\033[0m\\n' "\$logo_line"
    done
    printf '\\n'
    for info_line in "\${info[@]}"; do
      printf '%s\\n' "\$info_line"
    done
    printf '\\nTips: putar HP mendatar / cubit layar untuk zoom out agar spek tampil di samping logo.\\n'
  fi
  printf '\\n'
}

alias spek='__termux_look_banner'
alias jangkung='__termux_look_banner'

# Prompt dua baris gaya Kali:
# ┌──(user㉿host)-[~/folder]
# └─$
PS1='\\[\\033[1;${prompt_color}m\\]┌──(\\[\\033[1;37m\\]\${TERMUX_LOOK_USER}㉿\${TERMUX_LOOK_HOST}\\[\\033[1;${prompt_color}m\\])-[\\[\\033[1;37m\\]\\w\\[\\033[1;${prompt_color}m\\]]\\n└─\\[\\033[1;37m\\]\\$ \\[\\033[0m\\]'

if [ -z "\${TERMUX_LOOK_SHOWN:-}" ]; then
  export TERMUX_LOOK_SHOWN=1
  __termux_look_banner
fi
$MARKER_END
EOF
}

install_font() {
  local choice="$1" archive="" pattern="" label=""
  case "$choice" in
    1) archive="JetBrainsMono"; pattern="JetBrainsMonoNerdFontMono-Regular.ttf"; label="JetBrainsMono Nerd Font" ;;
    2) archive="FiraCode"; pattern="FiraCodeNerdFontMono-Regular.ttf"; label="FiraCode Nerd Font" ;;
    3) archive="Hack"; pattern="HackNerdFontMono-Regular.ttf"; label="Hack Nerd Font" ;;
    4) archive="UbuntuMono"; pattern="UbuntuMonoNerdFontMono-Regular.ttf"; label="UbuntuMono Nerd Font" ;;
    *) say "Font tidak diubah."; return 0 ;;
  esac

  say ""
  say "Memasang font $label..."
  pkg install -y curl unzip >/dev/null 2>&1 || true
  mkdir -p "$TERMUX_DIR" "$BACKUP_DIR"
  backup_file "$TERMUX_DIR/font.ttf"

  local tmpdir
  tmpdir="$(mktemp -d)"
  if curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$archive.zip" -o "$tmpdir/font.zip" \
     && unzip -o -j "$tmpdir/font.zip" "$pattern" -d "$tmpdir" >/dev/null 2>&1 \
     && [ -s "$tmpdir/$pattern" ]; then
    cp "$tmpdir/$pattern" "$TERMUX_DIR/font.ttf"
    say "Font $label terpasang."
  else
    say "Font gagal diunduh; font lama tetap dipakai."
  fi
  rm -rf "$tmpdir"
}

install_display_tools() {
  say ""
  say "Memasang neofetch untuk logo NetHunter penuh + spek HP di sampingnya..."
  if pkg install -y neofetch termux-api; then
    say "neofetch siap. Perintah tampil ulang: spek"
  else
    say "neofetch gagal dipasang; tampilan cadangan tetap dipakai."
  fi
}

install_distro() {
  local distro="$1"
  say ""
  say "Memasang $distro asli (userland Linux) via proot-distro..."
  say "Ini butuh internet dan ruang kosong. Tanpa root."
  pkg update -y && pkg install -y proot-distro || return 1
  if proot-distro list 2>/dev/null | grep -qi "$distro"; then
    proot-distro install "$distro" || say "Distro mungkin sudah terpasang."
  else
    say "Alias $distro tidak ditemukan di proot-distro versi ini."
    say "Cek daftar dengan: proot-distro list"
    return 1
  fi
  say ""
  say "Selesai. Masuk ke $distro dengan perintah: $distro"
  say "Keluar kembali ke Termux dengan perintah: exit"
}

restore_all() {
  say "Mengembalikan tampilan Termux seperti semula..."
  remove_block "$TERMUX_HOME/.bashrc"
  if [ -f "$BACKUP_DIR/font.ttf.bak" ]; then
    cp "$BACKUP_DIR/font.ttf.bak" "$TERMUX_DIR/font.ttf"
  else
    rm -f "$TERMUX_DIR/font.ttf"
  fi
  for name in colors.properties termux.properties; do
    if [ -f "$BACKUP_DIR/$name.bak" ]; then
      cp "$BACKUP_DIR/$name.bak" "$TERMUX_DIR/$name"
    else
      rm -f "$TERMUX_DIR/$name"
    fi
  done
  if command -v termux-reload-settings >/dev/null 2>&1; then
    termux-reload-settings || true
  fi
  say "Selesai. Tutup lalu buka lagi Termux."
}

main() {
  clear 2>/dev/null || true
  cat <<'EOF'
========================================
  TERMUX NETHUNTER LOOK
  Ubuntu / Debian / Kali NetHunter style
  Tanpa root
========================================

Pilih tampilan:
  1) Kali NetHunter  (hitam + hijau neon)  [disarankan]
  2) Ubuntu          (ungu khas Ubuntu)
  3) Debian          (hitam + merah Debian)
  4) Kembalikan tampilan semula
  0) Keluar
EOF
  local choice theme
  choice="$(ask 'Pilihan [1]: ')"
  choice="${choice:-1}"

  case "$choice" in
    1) theme="nethunter" ;;
    2) theme="ubuntu" ;;
    3) theme="debian" ;;
    4) restore_all; return 0 ;;
    0) say "Batal."; return 0 ;;
    *) say "Pilihan tidak dikenal."; return 1 ;;
  esac

  say ""
  say "Pilih font terminal:"
  say "  1) JetBrainsMono Nerd Font [disarankan]"
  say "  2) FiraCode Nerd Font"
  say "  3) Hack Nerd Font"
  say "  4) UbuntuMono Nerd Font"
  say "  0) Font lama saja"
  local font_choice
  font_choice="$(ask 'Pilihan font [1]: ')"
  font_choice="${font_choice:-1}"

  say ""
  say "Pilih warna font:"
  say "  1) Hijau neon [disarankan]"
  say "  2) Cyan"
  say "  3) Putih"
  say "  4) Kuning"
  say "  5) Merah"
  say "  6) Ungu"
  say "  7) Oranye"
  local color_choice font_color font_color_code
  color_choice="$(ask 'Pilihan warna [1]: ')"
  color_choice="${color_choice:-1}"
  case "$color_choice" in
    2) font_color="#00E5FF"; font_color_code="38;5;51" ;;
    3) font_color="#FFFFFF"; font_color_code="38;5;15" ;;
    4) font_color="#FFD75F"; font_color_code="38;5;221" ;;
    5) font_color="#FF3131"; font_color_code="38;5;196" ;;
    6) font_color="#B26BFF"; font_color_code="38;5;141" ;;
    7) font_color="#FF8700"; font_color_code="38;5;208" ;;
    *) font_color="#00FF66"; font_color_code="38;5;46" ;;
  esac

  touch "$TERMUX_HOME/.hushlogin"
  write_colors "$theme" "$font_color"
  install_font "$font_choice"
  write_shell_theme "$theme" "$font_color_code"

  if command -v termux-reload-settings >/dev/null 2>&1; then
    termux-reload-settings || true
  fi

  install_display_tools

  say ""
  say "Tampilan $theme sudah dipasang."
  say "Backup tampilan lama ada di: $BACKUP_DIR"
  say ""
  say "Mau sekalian pasang Linux aslinya di dalam Termux?"
  say "  1) Debian   (ringan, stabil) [disarankan]"
  say "  2) Ubuntu"
  say "  3) Kali Linux"
  say "  0) Tidak, tampilan saja"
  local distro_choice
  distro_choice="$(ask 'Pilihan [0]: ')"
  distro_choice="${distro_choice:-0}"
  case "$distro_choice" in
    1) install_distro debian ;;
    2) install_distro ubuntu ;;
    3) install_distro kali ;;
    *) say "Oke, tampilan saja." ;;
  esac

  say ""
  say "Terakhir: tutup Termux sepenuhnya, lalu buka lagi."
  say "Prompt baru akan tampil seperti Kali NetHunter."
}

main "$@"
