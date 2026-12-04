#!/usr/bin/env bash
# pan-uiux: entry point duy nhất — dispatcher tới các scanner/generator
# Usage:
#   ./pan-uiux.sh detect <path>        platform-detect
#   ./pan-uiux.sh a11y <path>          a11y-audit
#   ./pan-uiux.sh lint <path>          ui-lint
#   ./pan-uiux.sh scan <path>          repo-scan tổng hợp
#   ./pan-uiux.sh tokens <hex> [name]  sinh design tokens từ brand color
#   ./pan-uiux.sh deep <url-or-file>   a11y-deep (axe/pa11y nếu có)
#   ./pan-uiux.sh hook <file>          hook-ui-check (PreToolUse)
#   ./pan-uiux.sh update               NÂNG CẤP .pan-uiux từ repo nguồn (.source)
#   ./pan-uiux.sh test                 chạy test suite
set -u
ROOT="$(cd "$(dirname "$0")" && pwd)"

# Chế độ project đã cài: script nằm trong <project>/.pan-uiux/
if [ -f "$ROOT/.source" ]; then
  S="$ROOT/scripts"
  case "${1:-help}" in
    detect)  exec bash "$S/platform-detect.sh" "${@:2}" ;;
    a11y)    exec bash "$S/a11y-audit.sh" "${@:2}" ;;
    lint)    exec bash "$S/ui-lint.sh" "${@:2}" ;;
    scan)    exec bash "$S/repo-scan.sh" "${@:2}" ;;
    tokens)  exec bash "$S/token-gen.sh" "${@:2}" ;;
    deep)    exec bash "$S/a11y-deep.sh" "${@:2}" ;;
    hook)    exec bash "$ROOT/hook-ui-check.sh" "${@:2}" ;;
    update)
      SRC="$(cat "$ROOT/.source")"
      [ -f "$SRC/tools/sync.sh" ] || { echo "❌ Nguồn không còn: $SRC" >&2; exit 2; }
      bash "$SRC/tools/sync.sh" "$(dirname "$ROOT")" && \
        echo "✅ Đã nâng cấp .pan-uiux từ $SRC"
      ;;
    *)       sed -n '2,14p' "$0"; exit 0 ;;
  esac
  exit 0
fi

# Chế độ repo gốc (dev)
S="$ROOT/scripts"
cmd="${1:-help}"; shift 2>/dev/null || true

case "$cmd" in
  detect)  exec bash "$S/platform-detect.sh" "$@" ;;
  a11y)    exec bash "$S/a11y-audit.sh" "$@" ;;
  lint)    exec bash "$S/ui-lint.sh" "$@" ;;
  scan)    exec bash "$S/repo-scan.sh" "$@" ;;
  tokens)  exec bash "$S/token-gen.sh" "$@" ;;
  deep)    exec bash "$S/a11y-deep.sh" "$@" ;;
  hook)    exec bash "$ROOT/tools/hook-ui-check.sh" "$@" ;;
  test)    exec bash "$ROOT/tests/run-tests.sh" ;;
  *)       sed -n '2,14p' "$0"; exit 0 ;;
esac
