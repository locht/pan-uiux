#!/usr/bin/env bash
# pan-uiux: a11y-deep.sh — deep a11y scan bằng tool chuyên nếu có sẵn
# Usage: a11y-deep.sh <url|file.html> [--tool axe|pa11y|lighthouse]
# Detect tool khả dụng: npx @axe-core/cli, pa11y (npm), lighthouse (npm).
# Nếu không có tool nào → in hướng dẫn cài + checklist thủ công, exit 0.
# Không tự cài package (network cần user duyệt — theo AGENTS.md).
set -u

TARGET="${1:-}"
TOOL=""
while [ $# -gt 0 ]; do
  case "$1" in --tool) TOOL="$2"; shift 2;; *) shift;; esac
done

[ -z "$TARGET" ] && { echo "Usage: $0 <url|file.html> [--tool axe|pa11y|lighthouse]" >&2; exit 2; }

# Detect tool — CHỈ tool đã cài sẵn; không tự npx-download (network cần user duyệt)
have() { command -v "$1" >/dev/null 2>&1; }

if [ -z "$TOOL" ]; then
  have pa11y && TOOL=pa11y
  have lighthouse && TOOL=lighthouse
fi

echo "=== PAN-UIUX a11y-deep ==="
echo "Target: $TARGET"
echo "Tool: ${TOOL:-none}"

case "$TOOL" in
  axe)
    # chỉ chạy khi user chỉ định --tool axe (npx có thể tải package → network)
    echo "→ Chạy axe-core qua npx — CẦN NETWORK, tiếp tục? (Ctrl+C để hủy)"
    sleep 2
    if [ -f "$TARGET" ]; then
      echo "ℹ️  axe cần URL — hãy serve file trước (vd: python3 -m http.server)"
      exit 1
    fi
    npx --yes @axe-core/cli "$TARGET" 2>&1 | tail -60
    ;;
  pa11y)
    pa11y "$TARGET" 2>&1 | tail -60
    ;;
  lighthouse)
    lighthouse "$TARGET" --only-categories=accessibility --output=html --output-path=./a11y-report.html 2>&1 | tail -30
    echo "📄 Report: ./a11y-report.html"
    ;;
  *)
    cat <<'EOF'
⚠️  Không tìm thấy a11y tool chuyên (axe/pa11y/lighthouse).

Cài thủ công khi cần (cần network + user duyệt):
  npm i -g @axe-core/cli        # axe — WCAG rules đầy đủ nhất
  npm i -g pa11y               # pa11y — CLI đơn giản
  npm i -g lighthouse          # lighthouse — a11y + perf tổng hợp

Trong lúc chờ, dùng checklist thủ công:
  references/a11y-checklist.md — 57 success criteria WCAG 2.2 AA
  scripts/a11y-audit.sh        — heuristic scan local (không cần network)

Trên device thật:
  iOS: Accessibility Inspector (Xcode) + VoiceOver
  Android: Accessibility Scanner app + TalkBack
  Web: axe DevTools extension trong browser dev
EOF
    exit 0
    ;;
esac
