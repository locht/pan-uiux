#!/usr/bin/env bash
# pan-uiux: ui-lint.sh — quét vi phạm design-token / hardcode / anti-pattern
# Usage: ui-lint.sh <file-or-dir> [--no-fail]
# --no-fail: luôn exit 0 (dùng trong PreToolUse hook)
set -u

TARGET="${1:-.}"
NOFAIL=0
for a in "$@"; do [ "$a" = "--no-fail" ] && NOFAIL=1; done
[ -e "$TARGET" ] || { echo "❌ Không tồn tại: $TARGET" >&2; exit 2; }

EXTS_CSS="css|scss|less|sass|styl"
EXTS_UI="jsx|tsx|vue|svelte|html|htm|css|scss|less|swift|kt|dart"
BLOCK=0; WARN=0

report() {
  if [ "$1" = "BLOCK" ]; then BLOCK=$((BLOCK+1)); else WARN=$((WARN+1)); fi
  printf '%s %-52s %s\n' "$1" "$2" "$3"
}

# file định nghĩa tokens — cho phép hex/raw value
is_token_file() {
  case "$1" in
    *token*|*theme*|*palette*|*color*|*variable*|*vars*|*_ds.*|*design-system*|*ds/*) return 0 ;;
    *) return 1 ;;
  esac
}

scan_css_line() {
  local f="$1" n="$2" line="$3"
  # hex color trong non-token file (bỏ /* */ comment trước — tránh FP)
  if ! is_token_file "$f" && [ "${TOKEN_DEFS:-0}" != "1" ]; then
    nocomment=$(printf '%s' "$line" | sed -E 's#/\*.*\*/##g')
    if printf '%s' "$nocomment" | grep -qE '#[0-9a-fA-F]{3,8}\b'; then
      # bỏ qua trong comment
      printf '%s' "$line" | grep -qE '^\s*(//|/\*|\*)' || \
        report WARN "$f:$n" "hex color hardcode — dùng design token"
    fi
  fi
  # !important
  if printf '%s' "$line" | grep -q '!important'; then
    report WARN "$f:$n" "!important — override token thay vì ép"
  fi
  # font-size px nhỏ
  if printf '%s' "$line" | grep -qE 'font-size:\s*[0-9.]+px'; then
    px=$(printf '%s' "$line" | grep -oE 'font-size:\s*[0-9.]+' | grep -oE '[0-9.]+$')
    awk "BEGIN{exit !($px < 12)}" && report BLOCK "$f:$n" "font-size ${px}px < 12px — quá nhỏ để đọc"
  fi
  # fixed width lớn (px > 1200 hoặc vw cứng)
  if printf '%s' "$line" | grep -qE '(^|[^-])width:\s*[0-9]{4,}px'; then
    report WARN "$f:$n" "width cố định ≥1000px — kiểm tra responsive"
  fi
  # z-index cực lớn
  if printf '%s' "$line" | grep -qE 'z-index:\s*[0-9]{4,}'; then
    report WARN "$f:$n" "z-index ≥1000 — dấu hiệu stacking context lộn xộn"
  fi
  # position fixed + không safe-area (heuristic: fixed bottom/top trong css)
  if printf '%s' "$line" | grep -qE 'position:\s*fixed'; then
    printf '%s' "$line" | grep -qiE 'safe-area|env\(' || \
      report WARN "$f:$n" "position:fixed — kiểm tra safe-area-inset cho notch/home indicator"
  fi
}

scan_ui_line() {
  local f="$1" n="$2" line="$3"
  # hex trong JSX/TSX inline/style object
  case "$f" in
    *.jsx|*.tsx|*.vue|*.svelte|*.html|*.htm)
      if printf '%s' "$line" | grep -qE '#[0-9a-fA-F]{6}\b|#[0-9a-fA-F]{3}\b'; then
        printf '%s' "$line" | grep -qE 'color|background|fill|stroke|#[0-9a-fA-F]{3,8}' && \
          report WARN "$f:$n" "hex color trong UI code — đưa vào tokens/theme"
      fi
      # inline style với design property
      if printf '%s' "$line" | grep -qE 'style=\{\{|style="'; then
        printf '%s' "$line" | grep -qiE 'color|background|width|height|padding|margin|font' && \
          report WARN "$f:$n" "inline style cho design property — dùng class/token"
      fi
      # fontSize quá nhỏ trong inline style (U04/a11y)
      if printf '%s' "$line" | grep -qE 'fontSize:\s*[0-9]+'; then
        fs=$(printf '%s' "$line" | grep -oE 'fontSize:\s*[0-9]+' | grep -oE '[0-9]+')
        [ -n "$fs" ] && [ "$fs" -lt 12 ] && report WARN "$f:$n" "fontSize ${fs}px < 12px — quá nhỏ để đọc"
      fi
      # touch target quá nhỏ trong inline style (44pt/48dp — U04)
      if printf '%s' "$line" | grep -qE '(height|width|padding):\s*[0-9]+'; then
        sz=$(printf '%s' "$line" | grep -oE '(height|width):\s*[0-9]+' | grep -oE '[0-9]+$' | head -1)
        [ -n "$sz" ] && [ "$sz" -lt 40 ] && printf '%s' "$line" | grep -qiE 'button|onClick|<a ' && \
          report WARN "$f:$n" "control ${sz}px < 40px — touch target quá nhỏ (WCAG 2.5.8)"
      fi
      # hardcoded UI string trong JSX text node (>Text with spaces<) — i18n U08
      if printf '%s' "$line" | grep -qE '>[^<{}]*[A-Za-zÀ-ỹ][^<{}]*<'; then
        txt=$(printf '%s' "$line" | sed -E 's/.*>([^<{}]+)<.*/\1/' | tr -d '[:space:]')
        # ≥15 ký tự, có ít nhất 1 space trong bản gốc → có vẻ là câu UI
        raw=$(printf '%s' "$line" | sed -E 's/.*>([^<{}]+)<.*/\1/')
        len=${#txt}
        if [ "$len" -ge 15 ] && printf '%s' "$raw" | grep -q ' '; then
          report WARN "$f:$n" "hardcoded UI string \"$(printf '%s' "$raw" | cut -c1-40)\" — đưa vào i18n (U08)"
        fi
      fi
      ;;
    *.swift)
      printf '%s' "$line" | grep -qE 'Color\(red:|UIColor\(red:|#[0-9a-fA-F]{6}' && \
        report WARN "$f:$n" "hardcode color SwiftUI — dùng Color asset/token"
      ;;
    *.kt)
      printf '%s' "$line" | grep -qE 'Color\(0x|Color\.Red|Color\.Blue' && \
        report WARN "$f:$n" "hardcode color Compose — dùng MaterialTheme.colorScheme"
      ;;
    *.dart)
      printf '%s' "$line" | grep -qE 'Color\(0x' && \
        report WARN "$f:$n" "hardcode color Flutter — dùng Theme/ColorScheme"
      ;;
  esac
}

# fixed viewport meta thiếu viewport-fit
check_viewport() {
  local f="$1"
  case "$f" in
    *.html)
      if grep -qiE 'name="viewport"' "$f" && ! grep -qiE 'viewport-fit' "$f"; then
        report WARN "$f:1" "viewport thiếu viewport-fit=cover — safe-area-inset không hoạt động trên notch"
      fi
      ;;
  esac
}

if [ -f "$TARGET" ]; then
  FILES="$TARGET"
else
  FILES=$(find "$TARGET" -type f \( -iname "*.css" -o -iname "*.scss" -o -iname "*.less" -o -iname "*.sass" -o -iname "*.styl" -o -iname "*.jsx" -o -iname "*.tsx" -o -iname "*.vue" -o -iname "*.svelte" -o -iname "*.html" -o -iname "*.htm" -o -iname "*.swift" -o -iname "*.kt" -o -iname "*.dart" \) \
    ! -path "*/node_modules/*" ! -path "*/dist/*" ! -path "*/build/*" ! -path "*/.git/*" ! -path "*/Pods/*" ! -path "*/.dart_tool/*" \
    ! -path "*/.next/*" ! -path "*/.output/*" ! -path "*/.turbo/*" ! -path "*/.svelte-kit/*" ! -path "*/.expo/*" \
    ! -path "*/out/*" ! -path "*/coverage/*" ! -path "*/.vercel/*" ! -path "*/storybook-static/*" ! -path "*/.cache/*" 2>/dev/null)
fi

if [ -z "$FILES" ]; then
  echo "ℹ️  Không có file UI nào để lint."
  exit 0
fi

for f in $FILES; do
  [ -f "$f" ] || continue
  case "$f" in
    *.html|*.htm) check_viewport "$f" ;;
  esac
  # file định nghĩa CSS custom properties (:root { --x: ... }) → token file
  # (hrm-system index.css, Tailwind @theme...): hex trong đó là định nghĩa token
  if grep -qE '^\s*--[a-zA-Z0-9_-]+\s*:' "$f" 2>/dev/null && \
     grep -qE '(:root|@theme|data-theme|\.theme)' "$f" 2>/dev/null; then
    TOKEN_DEFS=1
  else
    TOKEN_DEFS=0
  fi
  n=0
  while IFS= read -r line; do
    n=$((n+1))
    case "$f" in
      *.css|*.scss|*.less|*.sass|*.styl) scan_css_line "$f" "$n" "$line" ;;
      *.html|*.htm)
        scan_css_line "$f" "$n" "$line"
        scan_ui_line "$f" "$n" "$line" ;;
      *) scan_ui_line "$f" "$n" "$line" ;;
    esac
  done < "$f"
done

echo ""
echo "═══════════════════════════════════════════"
echo " UI LINT: 🔴$BLOCK block  🟡$WARN warn"
echo "═══════════════════════════════════════════"
[ $BLOCK -gt 0 ] && echo "❌ Có BLOCK (font quá nhỏ) — fix trước merge."
echo "ℹ️  WARN = heuristic — token file được miễn hex; cân nhắc trước khi fix hàng loạt."
[ $BLOCK -gt 0 ] && [ $NOFAIL -eq 0 ] && exit 1 || exit 0
