#!/usr/bin/env bash
# pan-uiux: visual-diff.sh — screenshot diff cơ bản (Phase 4)
# Usage: visual-diff.sh <url> <baseline.png> [--viewport 1280x800] [--tool playwright|puppeteer]
# Cần: playwright (npx playwright) hoặc puppeteer-core + chrome — KHÔNG tự cài.
# Nếu không có tool → in hướng dẫn setup, exit 0.
set -u

URL="${1:-}"
BASE="${2:-}"
[ -z "$URL" ] || [ -z "$BASE" ] && { echo "Usage: $0 <url> <baseline.png> [--viewport WxH]" >&2; exit 2; }

VIEWPORT="1280x800"
while [ $# -gt 0 ]; do
  case "$1" in --viewport) VIEWPORT="$2"; shift 2;; *) shift;; esac
done
W="${VIEWPORT%x*}"; H="${VIEWPORT#*x}"
OUT="screenshot-$(date +%s).png"

echo "=== PAN-UIUX visual-diff ==="
echo "URL: $URL | viewport: ${W}x${H} | baseline: $BASE"

if command -v npx >/dev/null 2>&1 && npx playwright --version >/dev/null 2>&1; then
  echo "→ playwright khả dụng — chụp screenshot"
  npx playwright screenshot --viewport-size="$VIEWPORT" "$URL" "$OUT" 2>&1 | tail -5
  if [ -f "$OUT" ] && [ -f "$BASE" ]; then
    if command -v compare >/dev/null 2>&1; then
      compare -metric AE "$BASE" "$OUT" diff.png 2>&1 | head -3
      echo "📊 diff.png — metric AE (0 = giống hệt)"
    elif command -v magick >/dev/null 2>&1; then
      magick compare -metric AE "$BASE" "$OUT" diff.png 2>&1 | head -3
      echo "📊 diff.png"
    else
      echo "⚠️  Không có ImageMagick — so sánh thủ công: $OUT vs $BASE"
    fi
  fi
  exit 0
fi

cat <<'EOF'
⚠️  Chưa có playwright/ImageMagick — visual regression cần setup 1 lần:

  # Cài (cần network + user duyệt):
  npm i -D playwright && npx playwright install chromium
  npm i -D @playwright/test      # full visual-regression framework
  brew install imagemagick       # so sánh pixel

Sau đó dùng @playwright/test toHaveScreenshot() — chuẩn hơn script này.
Script này chỉ là wrapper nhanh cho chụp + diff đơn giản.
EOF
exit 0
