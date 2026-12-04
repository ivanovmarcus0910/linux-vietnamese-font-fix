#!/usr/bin/env bash
# Gỡ bản sửa font. Dùng --system nếu trước đó cài bằng --system.
set -euo pipefail
CONFS=(30-vietnamese-helvetica.conf 31-no-math-fallback.conf)
case "${1:-}" in
  "")       DEST="${XDG_CONFIG_HOME:-$HOME/.config}/fontconfig/conf.d"; SUDO= ;;
  --system) DEST=/etc/fonts/conf.d; SUDO=sudo ;;
  *) echo "Dùng: ./uninstall.sh [--system]" >&2; exit 1 ;;
esac
for f in "${CONFS[@]}"; do $SUDO rm -fv "$DEST/$f"; done
$SUDO fc-cache -f >/dev/null
echo "Đã gỡ. Khởi động lại trình duyệt để áp dụng."
