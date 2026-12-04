#!/usr/bin/env bash
# pan-uiux: run-tests.sh — chạy toàn bộ test cho các scanner
# Fixtures xấu PHẢI bị flag; fixtures sạch PHẢI pass.
# Usage: bash tests/run-tests.sh
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FIX="$ROOT/tests/fixtures"
PROJ="$FIX/projects"
PASS=0; FAIL=0

ok()   { PASS=$((PASS+1)); printf '  ✅ %s\n' "$1"; }
bad()  { FAIL=$((FAIL+1)); printf '  ❌ %s\n' "$1"; }
check(){ # desc expected_substring actual_output
  if printf '%s' "$3" | grep -q -e "$2"; then ok "$1"; else bad "$1 — mong đợi '$2', thực tế: $(printf '%s' "$3" | head -3 | tr '\n' '|')"; fi
}
check_not(){
  if printf '%s' "$3" | grep -q -e "$2"; then bad "$1 — KHÔNG mong đợi '$2' nhưng thấy"; else ok "$1"; fi
}

echo "=== PAN-UIUX test suite ==="

# ---------- platform-detect ----------
echo; echo "[platform-detect]"

OUT=$(bash "$ROOT/scripts/platform-detect.sh" "$PROJ/ios-demo" 2>&1); RC=$?
check "ios-demo → Apple iOS"             "iOS / iPadOS"  "$OUT"
check "ios-demo → HIG"                   "HIG"           "$OUT"
check "ios-demo exit=0"                  ""               "$( [ $RC -eq 0 ] && echo yes )"

OUT=$(bash "$ROOT/scripts/platform-detect.sh" "$PROJ/watchos-demo" 2>&1); RC=$?
check "watchos-demo → watchOS"           "WATCHOS"       "$OUT"
check "watchos-demo → glanceable"        "Glanceable"    "$OUT"

OUT=$(bash "$ROOT/scripts/platform-detect.sh" "$PROJ/rn-demo" 2>&1); RC=$?
check "rn-demo → multi-platform"         "MULTI-PLATFORM" "$OUT"
check "rn-demo → ios+android dirs"       "ios/"          "$OUT"
check_not "rn-demo không bị flag web"    "🌐 WEB"        "$OUT"

OUT=$(bash "$ROOT/scripts/platform-detect.sh" "$PROJ/electron-demo" 2>&1)
check "electron → ELECTRON"              "ELECTRON"      "$OUT"
check "electron → desktop+web refs"      "desktop.md"    "$OUT"

OUT=$(bash "$ROOT/scripts/platform-detect.sh" "$PROJ/capacitor-demo" 2>&1)
check "capacitor → multi-platform"       "MULTI-PLATFORM" "$OUT"
check "capacitor → ghi nhận capacitor"   "Capacitor"     "$OUT"

TMPD=$(mktemp -d)
mkdir -p "$TMPD/expo-app"; cp "$FIX/package-expo.json" "$TMPD/expo-app/package.json"
OUT=$(bash "$ROOT/scripts/platform-detect.sh" "$TMPD/expo-app" 2>&1)
check "expo → cross-platform mobile"     "REACT NATIVE"  "$OUT"
check "expo → đọc ios+android refs"      "ios.md"        "$OUT"

mkdir -p "$TMPD/android-app"; cp "$FIX/build.gradle.kts" "$TMPD/android-app/build.gradle.kts"
OUT=$(bash "$ROOT/scripts/platform-detect.sh" "$TMPD/android-app" 2>&1)
check "gradle android → Android"         "ANDROID"       "$OUT"
check "android → Material 3"             "Material"      "$OUT"

mkdir -p "$TMPD/web-app"; echo '<html><body>hi</body></html>' > "$TMPD/web-app/index.html"
OUT=$(bash "$ROOT/scripts/platform-detect.sh" "$TMPD/web-app" 2>&1)
check "html-only → Web"                  "WEB"           "$OUT"

mkdir -p "$TMPD/empty"
OUT=$(bash "$ROOT/scripts/platform-detect.sh" "$TMPD/empty" 2>&1); RC=$?
check "empty dir → không đoán mò"        "Không detect"  "$OUT"
check "empty dir exit=2"                 ""              "$( [ $RC -eq 2 ] && echo yes )"
check_not "empty dir không gán Web"      "🌐 WEB"        "$OUT"
rm -rf "$TMPD"

# ---------- a11y-audit ----------
echo; echo "[a11y-audit]"
OUT=$(bash "$ROOT/scripts/a11y-audit.sh" "$FIX/bad-ui.html" 2>&1); RC=$?
check "img thiếu alt"                   "thiếu alt"      "$OUT"
check "onClick div không keyboard"      "onClick"        "$OUT"
check "chặn zoom (maximum-scale)"       "zoom"           "$OUT"
check "tabindex dương"                  "tabindex"       "$OUT"
check "video không caption"             "track"          "$OUT"
check "exit=1 khi có block"             ""               "$( [ $RC -eq 1 ] && echo yes )"

OUT=$(bash "$ROOT/scripts/a11y-audit.sh" "$FIX/bad-ui.html" --no-fail 2>&1); RC=$?
check "--no-fail exit=0"                ""               "$( [ $RC -eq 0 ] && echo yes )"
check "--no-fail vẫn in findings"       "BLOCK"          "$OUT"

OUT=$(bash "$ROOT/scripts/a11y-audit.sh" "$FIX/clean-ui.jsx" 2>&1)
check_not "clean-ui không flag onClick" "onClick trên"    "$OUT"
check_not "clean-ui không flag alt"     "thiếu alt"      "$OUT"

# native heuristics
cat > "$FIX/bad-swift.swift" <<'EOF'
import SwiftUI
struct V: View {
  var body: some View {
    VStack {
      Text("Hello")
      Image(systemName: "star")
      Text("x").onTapGesture { go() }
    }
  }
}
EOF
OUT=$(bash "$ROOT/scripts/a11y-audit.sh" "$FIX/bad-swift.swift" 2>&1)
check "swift Text literal i18n"         "Localizable"    "$OUT"
check "swift Image thiếu label"         "accessibilityLabel" "$OUT"
check "swift onTapGesture warn"         "onTapGesture"   "$OUT"
rm "$FIX/bad-swift.swift"

# ---------- ui-lint ----------
echo; echo "[ui-lint]"
OUT=$(bash "$ROOT/scripts/ui-lint.sh" "$FIX/bad-ui.html" 2>&1); RC=$?
check "hex color hardcode"              "hex color"      "$OUT"
check "font-size quá nhỏ BLOCK"         "font-size"      "$OUT"
check "!important"                      "important"      "$OUT"
check "width cố định lớn"               "width cố định"  "$OUT"
check "position fixed safe-area"        "safe-area"      "$OUT"
check "viewport-fit thiếu"              "viewport-fit"   "$OUT"
[ $RC -eq 1 ] && ok "ui-lint exit=1" || bad "ui-lint exit=$RC"

OUT=$(bash "$ROOT/scripts/ui-lint.sh" "$FIX/tokens.css" 2>&1)
check_not "tokens.css miễn hex"         "hex color"      "$OUT"
check "tokens.css vẫn bắt !important"   "important"      "$OUT"

OUT=$(bash "$ROOT/scripts/ui-lint.sh" "$FIX/clean-ui.jsx" 2>&1)
check_not "clean-ui không flag"         "hex color"      "$OUT"

# ---------- hook-ui-check ----------
echo; echo "[hook-ui-check]"
OUT=$(bash "$ROOT/tools/hook-ui-check.sh" "$FIX/bad-ui.html" 2>&1); RC=$?
check "hook block file xấu"             "pan-uiux"       "$OUT"
[ $RC -eq 2 ] && ok "hook exit=2" || bad "hook exit=$RC"
OUT=$(bash "$ROOT/tools/hook-ui-check.sh" "$FIX/clean-ui.jsx" 2>&1); RC=$?
[ $RC -eq 0 ] && ok "hook pass file sạch" || bad "hook exit=$RC trên clean file"
OUT=$(bash "$ROOT/tools/hook-ui-check.sh" "$FIX/clean.js" 2>&1); RC=$?
[ $RC -eq 0 ] && ok "hook bỏ qua non-UI file" || bad "hook exit=$RC trên .js"

# ---------- token-gen ----------
echo; echo "[token-gen]"
OUT=$(bash "$ROOT/scripts/token-gen.sh" "#3b82f6" --name primary 2>/dev/null)
check "token-gen CSS vars"               "--color-primary-500" "$OUT"
check "token-gen dark variant"           "data-theme"        "$OUT"
check "token-gen tailwind"               "tailwind.config"   "$OUT"
check "token-gen compose"                "Color(0xFF"        "$OUT"
check "token-gen ios"                    "Assets.xcassets"   "$OUT"
OUT=$(bash "$ROOT/scripts/token-gen.sh" "#fff" --format css 2>/dev/null)
check "token-gen shorthand hex"          "--color-primary"   "$OUT"
OUT=$(bash "$ROOT/scripts/token-gen.sh" "not-a-color" 2>&1); RC=$?
[ $RC -eq 2 ] && ok "token-gen reject hex xấu" || bad "token-gen rc=$RC"

# ---------- a11y-deep ----------
echo; echo "[a11y-deep]"
OUT=$(bash "$ROOT/scripts/a11y-deep.sh" "http://localhost:9999" 2>&1); RC=$?
check "a11y-deep no-tool → hướng dẫn"    "a11y-checklist"   "$OUT"
[ $RC -eq 0 ] && ok "a11y-deep exit=0 khi no tool" || bad "a11y-deep rc=$RC"

# ---------- pan-uiux.sh dispatcher ----------
echo; echo "[pan-uiux.sh dispatcher]"
OUT=$(bash "$ROOT/pan-uiux.sh" detect "$PROJ/ios-demo" 2>&1)
check "dispatcher detect"                "iOS / iPadOS"     "$OUT"
OUT=$(bash "$ROOT/pan-uiux.sh" help 2>&1)
check "dispatcher help"                  "Usage"            "$OUT"
OUT=$(bash "$ROOT/pan-uiux.sh" tokens "#123456" --format css 2>/dev/null)
check "dispatcher tokens"                "--color-primary"  "$OUT"

OUT=$(bash "$ROOT/scripts/a11y-audit.sh" "$FIX/redteam/traps.html" 2>&1)
check "redteam: aria-hidden focusable"   "aria-hidden"     "$OUT"
check "redteam: icon-only link"          "aria-label"      "$OUT"
check "redteam: marquee no pause"        "marquee\|auto-scroll\|WCAG 2.2.2" "$OUT"

OUT=$(bash "$ROOT/scripts/ui-lint.sh" "$FIX/redteam/i18n.jsx" 2>&1)
check "redteam: i18n hardcoded strings"  "i18n"            "$OUT"

# ---------- repo-scan ----------
echo; echo "[repo-scan]"
OUT=$(bash "$ROOT/scripts/repo-scan.sh" "$FIX" 2>&1); RC=$?
check "repo-scan detect platform"       "platform-detect" "$OUT"
check "repo-scan chạy a11y"             "A11Y AUDIT"     "$OUT"
check "repo-scan chạy ui-lint"          "UI LINT"        "$OUT"
[ $RC -eq 1 ] && ok "repo-scan exit=1 (có block)" || bad "repo-scan exit=$RC"

echo
if [ $FAIL -eq 0 ]; then
  echo "=== ✅ TẤT CẢ TEST PASS ($PASS) ==="
else
  echo "=== ❌ $FAIL FAIL / $PASS PASS ==="
fi
exit $FAIL
