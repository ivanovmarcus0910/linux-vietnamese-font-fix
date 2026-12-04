#!/usr/bin/env bash
# Sửa lỗi ô vuông khi hiển thị tiếng Việt (Facebook, chữ "in đậm Unicode") trên Linux.
# Dùng: ./install.sh               -> cài cho người dùng hiện tại (không cần sudo)
#       ./install.sh --system      -> cài cho mọi người dùng (cần sudo)
#       ./install.sh --no-packages -> bỏ qua bước cài gói font
set -euo pipefail

CONFS=(30-vietnamese-helvetica.conf 31-no-math-fallback.conf)
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/fontconfig"
SYSTEM=0; PACKAGES=1
for a in "$@"; do
  case "$a" in
    --system) SYSTEM=1 ;;
    --no-packages) PACKAGES=0 ;;
    -h|--help) sed -n '2,5p' "$0"; exit 0 ;;
    *) echo "Tham số không hợp lệ: $a (xem --help)" >&2; exit 1 ;;
  esac
done

say()  { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m!!\033[0m %s\n' "$*" >&2; exit 1; }
has_family() { fc-list ":family=$1" family | grep -q .; }

command -v fc-cache >/dev/null || die "Không tìm thấy fontconfig (fc-cache)."
for f in "${CONFS[@]}"; do
  [[ -f "$SRC_DIR/$f" ]] || die "Thiếu $SRC_DIR/$f. Hãy chạy script từ thư mục repo đã tải về."
done

# 1. Cài font có đủ tiếng Việt nếu còn thiếu (Liberation Sans, DejaVu Serif)
if (( PACKAGES )) && ! { has_family "Liberation Sans" && has_family "DejaVu Serif"; }; then
  say "Đang cài font Liberation và DejaVu (cần sudo)..."
  if command -v apt-get >/dev/null; then
    sudo apt-get update && sudo apt-get install -y fonts-liberation fonts-dejavu-core
  elif command -v dnf >/dev/null; then
    sudo dnf install -y liberation-sans-fonts dejavu-serif-fonts
  elif command -v pacman >/dev/null; then
    sudo pacman -S --needed --noconfirm ttf-liberation ttf-dejavu
  elif command -v zypper >/dev/null; then
    sudo zypper install -y liberation-fonts dejavu-fonts
  else
    die "Không nhận ra trình quản lý gói. Hãy tự cài Liberation Sans và DejaVu Serif rồi chạy lại."
  fi
fi

# 2. Chép file cấu hình fontconfig
if (( SYSTEM )); then
  DEST=/etc/fonts/conf.d; SUDO=sudo
else
  DEST="${XDG_CONFIG_HOME:-$HOME/.config}/fontconfig/conf.d"; SUDO=
fi
$SUDO mkdir -p "$DEST"
for f in "${CONFS[@]}"; do
  $SUDO install -m 644 "$SRC_DIR/$f" "$DEST/$f"
  say "Đã cài $DEST/$f"
done

# 3. Làm mới bộ nhớ font và kiểm tra
$SUDO fc-cache -f >/dev/null
say "Kết quả:"
echo "   Helvetica       -> $(fc-match -f '%{family[0]}' Helvetica)"
echo "   Arial           -> $(fc-match -f '%{family[0]}' Arial)"
echo "   Chữ đậm Unicode -> $(fc-match -f '%{family[0]}' ':charset=1d41a')"
echo
say "Xong! Hãy tắt hẳn trình duyệt và các app (Chrome, Firefox, Discord...) rồi mở lại."
