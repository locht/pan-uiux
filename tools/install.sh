#!/usr/bin/env bash
# pan-uiux: install.sh — cài pan-uiux vào project đích
# Usage: install.sh <đường-dẫn-project> [--minimal] [--hook]
#   --minimal: chỉ copy AGENTS.md + scripts (không tạo plugin structure)
#   --hook:    cài thêm git pre-commit hook chạy a11y-audit + ui-lint
set -u

SRC="$(cd "$(dirname "$0")/.." && pwd)"
DST="${1:-}"
MINIMAL=0; HOOK=0
for a in "$@"; do
  [ "$a" = "--minimal" ] && MINIMAL=1
  [ "$a" = "--hook" ] && HOOK=1
done

[ -z "$DST" ] && { echo "Usage: $0 <project-dir> [--minimal] [--hook]" >&2; exit 2; }
[ -d "$DST" ] || { echo "❌ Không phải thư mục: $DST" >&2; exit 2; }

if [ "$MINIMAL" -eq 1 ]; then
  mkdir -p "$DST/.pan-uiux/scripts"
  cp "$SRC/AGENTS.md" "$DST/AGENTS.md"
  cp "$SRC"/scripts/*.sh "$DST/.pan-uiux/scripts/"
  cp "$SRC/tools/hook-ui-check.sh" "$DST/.pan-uiux/hook-ui-check.sh"
  chmod +x "$DST/.pan-uiux/scripts/"*.sh "$DST/.pan-uiux/hook-ui-check.sh"
  echo "✅ Minimal install → $DST (AGENTS.md + .pan-uiux/scripts/)"
else
  # Full: sync toàn bộ tool files
  bash "$SRC/tools/sync.sh" "$DST"
  echo ""
  echo "📌 Bước tiếp:"
  echo "   1. Review AGENTS.md đã sync vào project"
  echo "   2. Chạy thử: bash .pan-uiux/scripts/platform-detect.sh $DST"
  echo "   3. Chạy thử: bash .pan-uiux/scripts/repo-scan.sh $DST"
fi

# Cài git pre-commit hook nếu --hook
if [ "$HOOK" -eq 1 ]; then
  HOOKDIR="$DST/.git/hooks"
  if [ -d "$HOOKDIR" ]; then
    cp "$SRC/tools/git-hooks/pre-commit" "$HOOKDIR/pre-commit"
    chmod +x "$HOOKDIR/pre-commit"
    echo "✅ Đã cài git pre-commit hook → a11y-audit + ui-lint tự chạy mỗi commit"
  else
    echo "⚠️  $DST không phải git repo — bỏ qua hook (init git trước)"
  fi
fi
