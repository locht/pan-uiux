#!/usr/bin/env bash
# pan-uiux: a11y-audit.sh — quét vấn đề accessibility (WCAG 2.2 AA heuristics)
# Usage: a11y-audit.sh <file-or-dir> [--no-fail]
# --no-fail: luôn exit 0 (dùng trong PreToolUse hook)
# Lưu ý: script chỉ bắt heuristic — contrast thật, focus order, screen reader
# flow cần review thủ công (axe/Lighthouse/Accessibility Inspector).
set -u

TARGET="${1:-.}"
NOFAIL=0
for a in "$@"; do [ "$a" = "--no-fail" ] && NOFAIL=1; done
[ -e "$TARGET" ] || { echo "❌ Không tồn tại: $TARGET" >&2; exit 2; }

EXTS="html|htm|jsx|tsx|vue|svelte|css|scss|less"
BLOCK=0; WARN=0

report() { # level file:line msg
  if [ "$1" = "BLOCK" ]; then BLOCK=$((BLOCK+1)); else WARN=$((WARN+1)); fi
  printf '%s %-52s %s\n' "$1" "$2" "$3"
}

scan_file() {
  local f="$1" n=0
  while IFS= read -r line; do
    n=$((n+1))
    # img thiếu alt (img tag trên cùng dòng không có alt=)
    if printf '%s' "$line" | grep -qiE '<img[^>]*>'; then
      printf '%s' "$line" | grep -qiE 'alt=' || report BLOCK "$f:$n" "<img> thiếu alt attribute"
    fi
    # <div>/<span> có onClick nhưng không role/tabindex → không keyboard accessible
    if printf '%s' "$line" | grep -qiE '<(div|span)[^>]*on(click|Click)'; then
      printf '%s' "$line" | grep -qE 'role=|tabIndex|tabindex' || report BLOCK "$f:$n" "onClick trên <div>/<span> không role/tabindex — không dùng được bằng keyboard"
    fi
    # outline bị tắt không thay thế
    # (:focus thường ở dòng selector phía trên → nhìn window ±3 dòng)
    if printf '%s' "$line" | grep -qE 'outline:\s*(none|0)'; then
      lo=$((n>3 ? n-3 : 1)); hi=$((n+3))
      ctx=$(sed -n "${lo},${hi}p" "$f" 2>/dev/null)
      printf '%s' "$ctx" | grep -qiE ':focus|focus-visible|:focus-within' || \
        report WARN "$f:$n" "outline:none/0 — đảm bảo có :focus-visible thay thế"
    fi
    # tabindex dương (anti-pattern)
    if printf '%s' "$line" | grep -qE 'tabindex="?[1-9]'; then
      report WARN "$f:$n" "tabindex > 0 — phá vỡ tab order tự nhiên"
    fi
    # autofocus
    if printf '%s' "$line" | grep -qiE 'auto[Ff]ocus'; then
      report WARN "$f:$n" "autofocus — gây disorientation cho screen reader/keyboard user"
    fi
    # video không có track caption
    if printf '%s' "$line" | grep -qiE '<video[^>]*>'; then
      grep -qiE '<track' "$f" || report WARN "$f:$n" "<video> không thấy <track> captions"
    fi
    # user-scalable=no / maximum-scale → chặn zoom (WCAG fail)
    if printf '%s' "$line" | grep -qiE 'user-scalable\s*=\s*no|maximum-scale\s*=\s*1(\.0*)?["'"'"'\s>]'; then
      report BLOCK "$f:$n" "viewport chặn zoom — WCAG 1.4.4 fail"
    fi
    # aria-hidden trên element có thể focus (heuristic đơn giản)
    if printf '%s' "$line" | grep -qiE 'aria-hidden="true"'; then
      report WARN "$f:$n" "aria-hidden=true — kiểm tra element không chứa focusable content"
    fi
    # role=button giả trên div thiếu keyboard handler
    # (JSX thường trải handler/tabIndex xuống nhiều dòng → nhìn trước 8 dòng)
    if printf '%s' "$line" | grep -qE 'role="button"'; then
      if ! printf '%s' "$line" | grep -qE 'onKey|onKeyDown|tabIndex'; then
        ctx=$(sed -n "${n},$((n+8))p" "$f" 2>/dev/null)
        printf '%s' "$ctx" | grep -qE 'onKey|onKeyDown|tabIndex' || \
          report WARN "$f:$n" "role=button nhưng không thấy keyboard handler (±8 dòng)"
      fi
    fi
    # link icon-only không label (WCAG 2.4.4 / 4.1.2)
    if printf '%s' "$line" | grep -qiE '<a[^>]*>\s*<(svg|img|i)[ />]'; then
      printf '%s' "$line" | grep -qE 'aria-label|title=' || report WARN "$f:$n" "<a> chỉ chứa icon/img không text — cần aria-label"
    fi
    # auto-scroll/marquee text không pause (WCAG 2.2.2)
    if printf '%s' "$line" | grep -qiE 'marquee|scroll.*animation|animation.*scroll'; then
      printf '%s' "$line" | grep -qiE 'pause|hover.*stop' || report WARN "$f:$n" "auto-scroll text — cần pause on hover/focus (WCAG 2.2.2)"
    fi
    # ---- Native heuristics (SwiftUI / Compose / Flutter) ----
    case "$f" in
      *.swift)
        printf '%s' "$line" | grep -qE '(^|[^.])Text\("' && \
          report WARN "$f:$n" "Text(\"literal\") hardcode — đưa vào Localizable.strings (i18n)"
        printf '%s' "$line" | grep -qE '(^|[^.])Image\(' && \
          printf '%s' "$line" | grep -qvE 'accessibilityLabel|Label\(' && \
          report WARN "$f:$n" "Image( không thấy accessibilityLabel — VoiceOver sẽ đọc tên file"
        printf '%s' "$line" | grep -qE 'onTapGesture' && \
          printf '%s' "$line" | grep -qvE 'accessibilityAddTraits|Button' && \
          report WARN "$f:$n" "onTapGesture — đảm bảo có accessibility action tương đương"
        ;;
      *.kt|*.kts)
        printf '%s' "$line" | grep -qE '(^|[^.])Text\("' && \
          report WARN "$f:$n" "Text(\"literal\") hardcode — đưa vào strings.xml (i18n)"
        printf '%s' "$line" | grep -qE '(^|[^a-zA-Z])Image\(' && \
          printf '%s' "$line" | grep -qvE 'contentDescription' && \
          report WARN "$f:$n" "Image( không thấy contentDescription — TalkBack sẽ đọc tên resource"
        printf '%s' "$line" | grep -qE 'Modifier\.clickable|\.clickable\(' && \
          printf '%s' "$line" | grep -qvE 'semantics|Role\.' && \
          report WARN "$f:$n" "clickable không semantics/Role — TalkBack có thể không announce đúng"
        ;;
      *.dart)
        printf '%s' "$line" | grep -qE "(^|[^.])Text\('" && \
          report WARN "$f:$n" "Text('literal') hardcode — đưa vào AppLocalizations (i18n)"
        printf '%s' "$line" | grep -qE '(^|[^.])Image\.(asset|network|file)\(' && \
          printf '%s' "$line" | grep -qvE 'semanticLabel' && \
          report WARN "$f:$n" "Image không semanticLabel — screen reader đọc thiếu ngữ cảnh"
        ;;
    esac
  done < "$f"
}

# file-level: html thiếu lang; css animation không reduced-motion
file_level() {
  local f="$1"
  case "$f" in
    *.html|*.htm)
      head -20 "$f" | grep -qiE '<html[^>]*lang=' || report WARN "$f:1" "<html> thiếu lang attribute"
      ;;
    *.css|*.scss)
      if grep -qE 'animation:|@keyframes|transition:' "$f" && \
         ! grep -qiE 'prefers-reduced-motion' "$f"; then
        report WARN "$f:1" "file có animation nhưng không thấy prefers-reduced-motion"
      fi
      ;;
  esac
}

# collect files
if [ -f "$TARGET" ]; then
  FILES="$TARGET"
else
  FILES=$(find "$TARGET" -type f \( -iname "*.html" -o -iname "*.htm" -o -iname "*.jsx" -o -iname "*.tsx" -o -iname "*.vue" -o -iname "*.svelte" -o -iname "*.css" -o -iname "*.scss" -o -iname "*.less" -o -iname "*.swift" -o -iname "*.kt" -o -iname "*.kts" -o -iname "*.dart" \) \
    ! -path "*/node_modules/*" ! -path "*/dist/*" ! -path "*/build/*" ! -path "*/.git/*" ! -path "*/Pods/*" ! -path "*/.dart_tool/*" ! -path "*/DerivedData/*" \
    ! -path "*/.next/*" ! -path "*/.output/*" ! -path "*/.turbo/*" ! -path "*/.svelte-kit/*" ! -path "*/.expo/*" \
    ! -path "*/out/*" ! -path "*/coverage/*" ! -path "*/.vercel/*" ! -path "*/storybook-static/*" ! -path "*/.cache/*" 2>/dev/null)
fi

if [ -z "$FILES" ]; then
  echo "ℹ️  Không có file UI nào để quét (html/jsx/tsx/vue/svelte/css)."
  exit 0
fi

for f in $FILES; do
  [ -f "$f" ] || continue
  file_level "$f"
  scan_file "$f"
done

echo ""
echo "═══════════════════════════════════════════"
echo " A11Y AUDIT: 🔴$BLOCK block  🟡$WARN warn"
echo "═══════════════════════════════════════════"
[ $BLOCK -gt 0 ] && echo "❌ Có BLOCK — phải fix trước khi merge."
[ $BLOCK -eq 0 ] && [ $WARN -gt 0 ] && echo "⚠️  Chỉ có WARN — review theo references/a11y-checklist.md"
echo "ℹ️  Giới hạn: script không đo contrast thật, focus order, screen-reader flow."
[ $BLOCK -gt 0 ] && [ $NOFAIL -eq 0 ] && exit 1 || exit 0
