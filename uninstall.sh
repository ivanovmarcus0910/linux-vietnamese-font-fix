#!/usr/bin/env bash
# Gỡ bản sửa font. Dùng --system nếu trước đó cài bằng --system.
set -euo pipefail
CONFS=(30-vietnamese-helvetica.conf 31-no-math-fallback.conf)
if [[ "${1:-}" == "--system" ]]; then DEST=/etc/fonts/conf.d; SUDO=sudo
else DEST="${XDG_CONFIG_HOME:-$HOME/.config}/fontconfig/conf.d"; SUDO=; fi
for f in "${CONFS[@]}"; do $SUDO rm -fv "$DEST/$f"; done
$SUDO fc-cache -f >/dev/null
echo "Đã gỡ. Khởi động lại trình duyệt để áp dụng."
