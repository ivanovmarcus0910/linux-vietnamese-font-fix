#!/usr/bin/env bash
# Sửa lỗi ô vuông khi hiển thị tiếng Việt (Facebook, chữ "in đậm Unicode") trên Linux.
# Dùng: ./install.sh            -> cài cho người dùng hiện tại (không cần sudo)
#       ./install.sh --system   -> cài cho mọi người dùng (cần sudo)
#       ./install.sh --no-packages -> bỏ qua bước cài gói font
set -euo pipefail

REPO_RAW="${REPO_RAW:-https://raw.githubusercontent.com/ivanovmarcus0910/linux-vietnamese-font-fix/main}"
CONFS=(30-vietnamese-helvetica.conf 31-no-math-fallback.conf)
SYSTEM=0; PACKAGES=1
for a in "$@"; do
  case "$a" in
    --system) SYSTEM=1 ;;
    --no-packages) PACKAGES=0 ;;
    -h|--help) sed -n '2,6p' "$0"; exit 0 ;;
    *) echo "Tham số không hợp lệ: $a" >&2; exit 1 ;;
  esac
done

say() { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*" >&2; }
has_family() { fc-list ":family=$1" family | grep -q .; }

command -v fc-cache >/dev/null || { warn "Không tìm thấy fontconfig (fc-cache)."; exit 1; }

# 1. Cài font có đủ tiếng Việt nếu còn thiếu
if (( PACKAGES )) && ! { has_family "Liberation Sans" && has_family "DejaVu Serif" && has_family "Noto Sans"; }; then
  say "Đang cài font Liberation, DejaVu, Noto (cần sudo)..."
  if command -v apt-get >/dev/null; then
    sudo apt-get update && sudo apt-get install -y fonts-liberation2 fonts-dejavu-core fonts-noto-core
  elif command -v dnf >/dev/null; then
    sudo dnf install -y liberation-sans-fonts dejavu-serif-fonts google-noto-sans-fonts
  elif command -v pacman >/dev/null; then
    sudo pacman -S --needed --noconfirm ttf-liberation ttf-dejavu noto-fonts
  elif command -v zypper >/dev/null; then
    sudo zypper install -y liberation-fonts dejavu-fonts noto-sans-fonts
  else
    warn "Không nhận ra trình quản lý gói. Hãy tự cài Liberation Sans, DejaVu Serif, Noto Sans."
  fi
fi

# 2. Chép file cấu hình fontconfig
if (( SYSTEM )); then
  DEST=/etc/fonts/conf.d; SUDO=sudo
else
  DEST="${XDG_CONFIG_HOME:-$HOME/.config}/fontconfig/conf.d"; SUDO=
fi
$SUDO mkdir -p "$DEST"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd)/fontconfig"
for f in "${CONFS[@]}"; do
  if [[ -f "$SRC_DIR/$f" ]]; then
    $SUDO install -m 644 "$SRC_DIR/$f" "$DEST/$f"
  else  # chạy qua curl | bash: tải file từ GitHub
    tmp=$(mktemp); curl -fsSL "$REPO_RAW/fontconfig/$f" -o "$tmp"
    $SUDO install -m 644 "$tmp" "$DEST/$f"; rm -f "$tmp"
  fi
  say "Đã cài $DEST/$f"
done

# 3. Làm mới bộ nhớ font và kiểm tra
$SUDO fc-cache -f >/dev/null
say "Kết quả:"
printf '   Helvetica           -> %s\n' "$(fc-match -f '%{family[0]}' Helvetica)"
printf '   Arial               -> %s\n' "$(fc-match -f '%{family[0]}' Arial)"
printf '   Chữ đậm Unicode 𝐚   -> %s\n' "$(fc-match -f '%{family[0]}' ':charset=1d41a')"
printf '   Dấu móc ơ/ư (U+031B) -> %s\n' "$(fc-match -f '%{family[0]}' ':charset=31b')"
echo
say "Xong! Hãy tắt hẳn trình duyệt và các app (Chrome, Firefox, Discord...) rồi mở lại."
