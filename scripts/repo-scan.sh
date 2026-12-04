#!/usr/bin/env bash
# pan-uiux: repo-scan.sh — tổng hợp platform-detect + a11y-audit + ui-lint
# Usage: repo-scan.sh <thư-mục-project>
set -u

DIR="${1:-.}"
[ -d "$DIR" ] || { echo "❌ Không phải thư mục: $DIR" >&2; exit 2; }
ROOT="$(cd "$(dirname "$0")" && pwd)"

echo "╔══════════════════════════════════════════╗"
echo "║   PAN-UIUX repo-scan: $DIR"
echo "╚══════════════════════════════════════════╝"
echo ""

echo "┌─ [1/3] platform-detect"
bash "$ROOT/platform-detect.sh" "$DIR"
echo ""

echo "┌─ [2/3] a11y-audit"
bash "$ROOT/a11y-audit.sh" "$DIR"
RC_A11Y=$?
echo ""

echo "┌─ [3/3] ui-lint"
bash "$ROOT/ui-lint.sh" "$DIR"
RC_LINT=$?
echo ""

echo "═══════════════════════════════════════════"
if [ $RC_A11Y -eq 0 ] && [ $RC_LINT -eq 0 ]; then
  echo " ✅ repo-scan: không có BLOCK"
  exit 0
else
  echo " ❌ repo-scan: có BLOCK — xem chi tiết phía trên"
  exit 1
fi
