#!/usr/bin/env bash
# pan-uiux installer — chạy được không cần clone:
#   curl -fsSL https://raw.githubusercontent.com/locht/pan-uiux/main/install.sh | bash -s -- /path/to/project [--minimal] [--hook]
# Script tự tải tarball repo về tmp, giải nén, rồi gọi tools/install.sh.
set -u

REPO="https://github.com/locht/pan-uiux"
DST="${1:-}"
[ -z "$DST" ] && { echo "Usage: install.sh <project-dir> [--minimal] [--hook]" >&2; exit 2; }
[ -d "$DST" ] || { echo "❌ Không phải thư mục: $DST" >&2; exit 2; }

command -v curl >/dev/null || { echo "❌ Cần curl" >&2; exit 2; }
command -v tar  >/dev/null || { echo "❌ Cần tar" >&2; exit 2; }

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

echo "📦 Đang tải pan-uiux từ $REPO ..."
if ! curl -fsSL "$REPO/archive/refs/heads/main.tar.gz" -o "$TMP/pan-uiux.tar.gz"; then
  # fallback: thử master
  curl -fsSL "$REPO/archive/refs/heads/master.tar.gz" -o "$TMP/pan-uiux.tar.gz" || \
    { echo "❌ Tải thất bại — kiểm tra mạng hoặc clone thủ công" >&2; exit 1; }
fi

tar xzf "$TMP/pan-uiux.tar.gz" -C "$TMP" || { echo "❌ Giải nén thất bại" >&2; exit 1; }
SRC_DIR=$(find "$TMP" -maxdepth 1 -type d -name "pan-uiux*" | head -1)
[ -f "$SRC_DIR/tools/install.sh" ] || { echo "❌ Cấu trúc repo lạ — clone thủ công rồi chạy tools/install.sh" >&2; exit 1; }

bash "$SRC_DIR/tools/install.sh" "$@"
