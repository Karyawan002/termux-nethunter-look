#!/data/data/com.termux/files/usr/bin/bash
# Termux Zsh Look — tampilan Termux berbasis Zsh.
# Pilihan: Kali-like (Oh My Zsh), Powerlevel10k, atau Pure Zsh Jangkung.
# Lengkap autosuggestions + syntax highlighting + logo NetHunter & spek HP.
# Tanpa root. Jalankan: bash termux-zsh-look.sh
# Kembalikan .zshrc lama: bash termux-zsh-look.sh --restore

set -u

HOME_DIR="${HOME:-/data/data/com.termux/files/home}"
BACKUP_DIR="$HOME_DIR/.termux-nethunter-look-backup"
ZSHRC="$HOME_DIR/.zshrc"
OMZ_DIR="$HOME_DIR/.oh-my-zsh"
CUSTOM_DIR="$OMZ_DIR/custom"

say() { printf '%s\n' "$*"; }
ask() {
  local prompt="$1" answer
  printf '%s' "$prompt" >&2
  IFS= read -r answer || answer=""
  printf '%s' "$answer"
}

clone_or_update() {
  local url="$1" dest="$2"
  if [ -d "$dest/.git" ]; then
    git -C "$dest" pull --ff-only >/dev/null 2>&1 || true
  elif [ ! -e "$dest" ]; then
    git clone --depth=1 "$url" "$dest" || return 1
  fi
}

restore_zshrc() {
  if [ -f "$BACKUP_DIR/zshrc.bak" ]; then
    cp "$BACKUP_DIR/zshrc.bak" "$ZSHRC"
    say ".zshrc lama dikembalikan."
  else
    say "Tidak ada backup .zshrc."
  fi
  rm -f "$HOME_DIR/.hushlogin"
  say "Untuk kembali ke bash: chsh -s bash"
}

if [ "${1:-}" = "--restore" ]; then
  restore_zshrc
  exit 0
fi

clear 2>/dev/null || true
cat <<'EOF'
========================================
  TERMUX ZSH LOOK
  Tampilan Termux berbasis Zsh
========================================

Pilih tema Zsh:
  1) Kali-like      prompt dua baris seperti Kali Linux [disarankan]
  2) Powerlevel10k  prompt modern penuh ikon
  3) Pure Zsh       ringan, tanpa Oh My Zsh
  0) Keluar
EOF

choice="$(ask 'Pilihan [1]: ')"
choice="${choice:-1}"
case "$choice" in
  1|2|3) ;;
  0) say "Batal."; exit 0 ;;
  *) say "Pilihan tidak dikenal."; exit 1 ;;
esac

user_name="$(ask 'Nama tampilan [Jangkung]: ')"
user_name="${user_name:-Jangkung}"
host_name="$(ask 'Nama host [nethunter]: ')"
host_name="${host_name:-nethunter}"

say ""
say "Pilih warna prompt:"
say "  1) Hijau neon [disarankan]"
say "  2) Cyan"
say "  3) Putih"
say "  4) Kuning"
say "  5) Merah"
say "  6) Ungu"
say "  7) Oranye"
color_choice="$(ask 'Pilihan warna [1]: ')"
color_choice="${color_choice:-1}"
case "$color_choice" in
  2) prompt_color="51" ;;
  3) prompt_color="15" ;;
  4) prompt_color="221" ;;
  5) prompt_color="196" ;;
  6) prompt_color="141" ;;
  7) prompt_color="208" ;;
  *) prompt_color="46" ;;
esac

say ""
say "Memasang zsh, git, curl, neofetch..."
pkg install -y zsh git curl neofetch termux-api || {
  say "Gagal memasang paket. Cek koneksi lalu jalankan lagi."
  exit 1
}

touch "$HOME_DIR/.hushlogin"
mkdir -p "$BACKUP_DIR"
if [ -f "$ZSHRC" ] && [ ! -f "$BACKUP_DIR/zshrc.bak" ]; then
  cp "$ZSHRC" "$BACKUP_DIR/zshrc.bak"
fi

theme_line=""
plugins_line="plugins=(git zsh-autosuggestions zsh-syntax-highlighting)"
use_omz=1

if [ "$choice" = "3" ]; then
  use_omz=0
  say "Mode Pure Zsh: Oh My Zsh dilewati."
  clone_or_update "https://github.com/zsh-users/zsh-autosuggestions" "$HOME_DIR/.zsh/zsh-autosuggestions"
  clone_or_update "https://github.com/zsh-users/zsh-syntax-highlighting.git" "$HOME_DIR/.zsh/zsh-syntax-highlighting"
else
  say "Memasang Oh My Zsh + plugin..."
  clone_or_update "https://github.com/ohmyzsh/ohmyzsh.git" "$OMZ_DIR" || {
    say "Gagal clone Oh My Zsh."
    exit 1
  }
  mkdir -p "$CUSTOM_DIR/plugins" "$CUSTOM_DIR/themes"
  clone_or_update "https://github.com/zsh-users/zsh-autosuggestions" "$CUSTOM_DIR/plugins/zsh-autosuggestions"
  clone_or_update "https://github.com/zsh-users/zsh-syntax-highlighting.git" "$CUSTOM_DIR/plugins/zsh-syntax-highlighting"

  if [ "$choice" = "1" ]; then
    say "Memasang tema Kali-like..."
    curl -fsSL "https://raw.githubusercontent.com/clamy54/kali-like-zsh-theme/master/kali-like.zsh-theme" \
      -o "$CUSTOM_DIR/themes/kali-like.zsh-theme" || say "Tema Kali-like gagal diunduh; prompt Jangkung tetap dipakai."
    theme_line='ZSH_THEME="kali-like"'
  else
    say "Memasang tema Powerlevel10k..."
    clone_or_update "https://github.com/romkatv/powerlevel10k.git" "$CUSTOM_DIR/themes/powerlevel10k"
    theme_line='ZSH_THEME="powerlevel10k/powerlevel10k"'
  fi
fi

cat > "$ZSHRC" <<EOF
# Termux Zsh Look — dibuat oleh termux-zsh-look.sh
export USER="$user_name"
export HOSTNAME="$host_name"
export TERMUX_LOOK_USER="$user_name"
export TERMUX_LOOK_HOST="$host_name"
export LANG="\${LANG:-en_US.UTF-8}"
export EDITOR="\${EDITOR:-nano}"

HISTFILE="\$HOME/.zsh_history"
HISTSIZE=5000
SAVEHIST=5000
setopt HIST_IGNORE_DUPS SHARE_HISTORY AUTO_CD INTERACTIVE_COMMENTS
autoload -Uz compinit && compinit -i
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

alias ll='ls -lah --color=auto'
alias la='ls -A --color=auto'
alias l='ls -CF --color=auto'
alias cls='clear'
alias update='pkg update && pkg upgrade'
alias install='pkg install'
alias debian='proot-distro login debian'
alias ubuntu='proot-distro login ubuntu'
alias kali='proot-distro login kali'
alias spek='neofetch --ascii_distro Kali --ascii_colors 1 1 1 1 1 1 --disable title underline --colors 1 1 1 1 1 1 --color_blocks off'
alias jangkung='spek'
EOF

if [ "$use_omz" = "1" ]; then
  cat >> "$ZSHRC" <<EOF

typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet
export ZSH="\$HOME/.oh-my-zsh"
$theme_line
$plugins_line
source "\$ZSH/oh-my-zsh.sh"
EOF
else
  cat >> "$ZSHRC" <<'EOF'

[ -f "$HOME/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh" ] && source "$HOME/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh"
[ -f "$HOME/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ] && source "$HOME/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
EOF
fi

# Prompt Jangkung dua baris untuk Kali-like dan Pure Zsh.
# Powerlevel10k memakai prompt bawaannya sendiri.
if [ "$choice" != "2" ]; then
  cat >> "$ZSHRC" <<EOF

PROMPT='%F{$prompt_color}┌──(%B%F{white}\${TERMUX_LOOK_USER}㉿\${TERMUX_LOOK_HOST}%b%F{$prompt_color})-[%B%F{white}%~%b%F{$prompt_color}]
└─%B%F{white}\$%b%f '
RPROMPT='%F{240}%*%f'
EOF
fi

cat >> "$ZSHRC" <<'EOF'

if [[ -z "${TERMUX_LOOK_SHOWN:-}" ]]; then
  export TERMUX_LOOK_SHOWN=1
  command -v neofetch >/dev/null 2>&1 && { clear; spek; }
fi
EOF

if command -v chsh >/dev/null 2>&1; then
  chsh -s zsh >/dev/null 2>&1 || true
fi

say ""
say "Zsh Look selesai dipasang."
say "Backup .zshrc lama: $BACKUP_DIR/zshrc.bak"
say "Tutup Termux sepenuhnya lalu buka lagi, atau jalankan: exec zsh"
say "Tampil logo + spek lagi: spek"
if [ "$choice" = "2" ]; then
  say "Powerlevel10k: jalankan 'p10k configure' untuk mengatur ikon prompt."
fi
