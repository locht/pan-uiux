#!/usr/bin/env bash
# pan-uiux: ref-freshness.sh — liệt kê references/ quá hạn review
# Usage: ref-freshness.sh [thư-mục-references] [--max-age-months N]
# Mặc định: references/ cạnh script, max-age 6 tháng.
# Exit 0 luôn (report-only, dùng trong CI định kỳ).
set -u

DIR="${1:-$(cd "$(dirname "$0")/../references" 2>/dev/null && pwd || echo references)}"
MAX_AGE=6
for a in "$@"; do [ "$a" = "--max-age-months" ] && MAX_AGE="${2:-6}"; done
[ -d "$DIR" ] || { echo "❌ Không phải thư mục: $DIR" >&2; exit 2; }

TODAY=$(date +%s)
STALE=0; MISSING=0; OK=0

echo "=== PAN-UIUX reference freshness (max ${MAX_AGE} tháng) ==="
echo "Dir: $DIR"
echo ""

for f in "$DIR"/*.md; do
  [ -f "$f" ] || continue
  name=$(basename "$f")
  lv=$(grep -oE 'last-verified: [0-9]{4}-[0-9]{2}' "$f" | head -1 | grep -oE '[0-9]{4}-[0-9]{2}')
  if [ -z "$lv" ]; then
    MISSING=$((MISSING+1))
    printf '⚪ %-28s chưa có last-verified\n' "$name"
    continue
  fi
  # tính tháng chênh: (Y2-Y1)*12 + (M2-M1)
  y1=${lv%-*}; m1=${lv#*-}
  y2=$(date +%Y); m2=$(date +%m)
  age=$(( (y2-y1)*12 + (m2-m1) ))
  if [ "$age" -gt "$MAX_AGE" ]; then
    STALE=$((STALE+1))
    printf '🔴 %-28s last-verified %s — QUÁ HẠN %d tháng\n' "$name" "$lv" "$age"
  elif [ "$age" -gt $((MAX_AGE-1)) ]; then
    printf '🟡 %-28s last-verified %s — sắp hết hạn (%d tháng)\n' "$name" "$lv" "$age"
  else
    OK=$((OK+1))
    printf '🟢 %-28s last-verified %s\n' "$name" "$lv"
  fi
done

echo ""
echo "Kết quả: 🟢$OK còn hạn | 🟡sắp hạn | 🔴$STALE quá hạn | ⚪$MISSING thiếu marker"
echo "Action: với file 🔴/🟡 — đối chiếu guideline mới nhất của platform"
echo "(Apple HIG / Material / WCAG / Fluent release notes) rồi cập nhật"
echo "nội dung + bump last-verified."
exit 0
