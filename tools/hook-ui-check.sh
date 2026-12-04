#!/usr/bin/env bash
# pan-uiux: hook-ui-check.sh — PreToolUse hook cho Claude Code (và tool tương tự)
# Chạy a11y-audit + ui-lint trên file sắp được Edit/Write.
# Input: JSON tool input trên stdin (Claude Code) hoặc đường dẫn file ở $1.
# Exit: 0 = OK/warn; 2 = BLOCK (có 🔴 trong file UI).
#
# Claude Code settings.json:
#   { "hooks": { "PreToolUse": [ { "matcher": "Edit|Write|MultiEdit",
#     "hooks": [ { "type": "command",
#       "command": "bash /path/to/pan-uiux/tools/hook-ui-check.sh" } ] } ] } }
set -u

SCRIPT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
# scripts có thể nằm ở tools/../scripts hoặc .pan-uiux/scripts
if [ -d "$SCRIPT_DIR/scripts" ]; then
  SDIR="$SCRIPT_DIR/scripts"
elif [ -d "$SCRIPT_DIR/.pan-uiux/scripts" ]; then
  SDIR="$SCRIPT_DIR/.pan-uiux/scripts"
else
  exit 0  # không tìm thấy scripts → không chặn
fi
A11Y="$SDIR/a11y-audit.sh"
LINT="$SDIR/ui-lint.sh"

# Lấy file path: ưu tiên $1, fallback parse JSON stdin (file_path)
TARGET="${1:-}"
if [ -z "$TARGET" ] && [ ! -t 0 ]; then
  JSON=$(cat 2>/dev/null || true)
  TARGET=$(printf '%s' "$JSON" | grep -oE '"file_path"[[:space:]]*:[[:space:]]*"[^"]+"' | head -1 | sed -E 's/.*"([^"]+)"$/\1/')
fi

[ -z "$TARGET" ] && exit 0
[ -f "$TARGET" ] || exit 0

# Chỉ check file UI — bỏ qua docs/config/asset
case "$TARGET" in
  *.md|*.txt|*.json|*.yaml|*.yml|*.toml|*.cfg|*.ini|*.xml|*.gradle|*.kts|\
  *.png|*.jpg|*.jpeg|*.gif|*.webp|*.svg|*.ico|*.mp3|*.wav|*.ogg|*.mp4|*.ttf|*.otf|*.woff*|*.zip|*.pdf|*.lock|*.sum|*.xcstrings|*.strings|*.storyboard|*.xib|*.plist|*.entitlements|*.metal|*.glsl|*.proto|*.sql|*.sh|*.bash|*.py|*.rb|*.go|*.rs|*.c|*.h|*.cpp|*.java|*.cs|*.lua|*.gd|*.m|*.mm) exit 0;;
esac

# Phải là file UI (extension check)
case "$TARGET" in
  *.html|*.htm|*.jsx|*.tsx|*.vue|*.svelte|*.css|*.scss|*.less|*.sass|*.styl|*.swift|*.kt|*.dart) ;;
  *) exit 0;;
esac

OUT=$(bash "$A11Y" "$TARGET" --no-fail 2>&1)
OUT2=$(bash "$LINT" "$TARGET" --no-fail 2>&1)

# In warn để agent/user thấy
printf '%s\n%s\n' "$OUT" "$OUT2" | grep -E '🔴|🟡|BLOCK|WARN' | head -20

# Block khi có BLOCK-level finding
if printf '%s\n%s\n' "$OUT" "$OUT2" | grep -qE 'BLOCK ' || \
   printf '%s\n%s\n' "$OUT" "$OUT2" | grep -qE '^BLOCK'; then
  echo "⛔ pan-uiux: file UI có BLOCK — sửa trước khi tiếp tục"
  echo "   (xem rules/RULES.md U03 a11y / U04 tokens; refs: a11y-checklist.md)"
  exit 2
fi

exit 0
