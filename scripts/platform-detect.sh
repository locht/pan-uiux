#!/usr/bin/env bash
# pan-uiux: platform-detect.sh — detect platform đích của project UI
# Usage: platform-detect.sh <thư-mục-project>
# Exit: 0 = detect được platform; 2 = không nhận diện (KHÔNG đoán mò — hỏi user)
# Output: platform + design language + references cần đọc.
set -u

TARGET="${1:-.}"
[ $# -eq 0 ] && { echo "Usage: $0 <project-dir>" >&2; exit 2; }
[ -d "$TARGET" ] || { echo "❌ Không phải thư mục: $TARGET" >&2; exit 2; }
cd "$TARGET" || exit 2

echo "=== PAN-UIUX platform-detect ==="
echo "Project: $(pwd)"
echo ""

FOUND=0
PLATFORMS=""
note() { echo "  → $1"; }
mark() { FOUND=1; PLATFORMS="$PLATFORMS $1"; }

pkg_has() { [ -f package.json ] && grep -q "\"$1\"" package.json; }

# pkg_has_deep: tìm dep trong package.json ở root HOẶC subdir (vd frontend/package.json)
# — monorepo/desktop-app thường đặt electron trong frontend/ chứ không ở root.
pkg_has_deep() {
  local dep="$1"
  pkg_has "$dep" && return 0
  find . -maxdepth 3 -name package.json ! -path "*/node_modules/*" -exec grep -l "\"$dep\"" {} + 2>/dev/null | head -1 | grep -q .
}

# ---------- Multi-platform shells (RN/Flutter/Ionic/Capacitor/KMP) ----------
MULTI=""
for d in ios android web macos windows linux; do
  [ -d "$d" ] && MULTI="$MULTI $d/"
done
CAPACITOR=0
ls capacitor.config.* >/dev/null 2>&1 && CAPACITOR=1
IONIC=0
[ -f ionic.config.json ] && IONIC=1

if [ -n "$MULTI" ] || [ $CAPACITOR -eq 1 ] || [ $IONIC -eq 1 ]; then
  echo "📱 MULTI-PLATFORM project (thư mục con: ${MULTI:-none})"
  mark "multi"
  [ $CAPACITOR -eq 1 ] && note "Capacitor config → web app wrap thành iOS/Android"
  [ $IONIC -eq 1 ] && note "Ionic config → hybrid mobile (web tech)"
  # xác định framework chính
  if [ -f pubspec.yaml ]; then
    echo "  Framework: Flutter"
    note "pubspec.yaml → đọc dependencies để biết target"
  elif pkg_has "react-native" || pkg_has "expo"; then
    echo "  Framework: React Native / Expo"
  elif pkg_has "@ionic" || [ $IONIC -eq 1 ]; then
    echo "  Framework: Ionic"
  else
    echo "  Framework: chưa rõ (kiểm tra package.json/pubspec)"
  fi
  echo ""
  echo "  Platforms con:${MULTI:- (không thấy thư mục con)}"
  echo "  → Mỗi platform con dùng design language RIÊNG:"
  echo "     ios/ → Apple HIG | android/ → Material 3 | web/ → web.md"
  echo "  → Đọc: references/platform-matrix.md + ios.md + android.md"
fi

# ---------- Native Apple (xcodeproj tìm đệ quy) ----------
XCODE=$(find . -maxdepth 5 \( -name "*.xcodeproj" -o -name "*.xcworkspace" \) 2>/dev/null | head -1)
PBX=$(find . -maxdepth 6 -name "project.pbxproj" 2>/dev/null | head -1)
SWIFT_FILES=$(find . -maxdepth 6 -name "*.swift" ! -path "*/Pods/*" 2>/dev/null | head -20)

if [ -n "$XCODE" ] || [ -n "$PBX" ] || [ -n "$SWIFT_FILES" ] || [ -f Package.swift ] || [ -f Podfile ]; then
  echo ""
  # visionOS / watchOS / macOS target detection qua pbxproj + file names
  if { [ -n "$PBX" ] && grep -qiE 'xros|visionos|realitykit|immersivespace' "$PBX" 2>/dev/null; } || \
     find . -maxdepth 6 -name "*.swift" ! -path "*/Pods/*" -exec grep -liE 'ImmersiveSpace|RealityKit|ARKit|visionOS' {} + 2>/dev/null | head -1 | grep -q .; then
    echo "🥽 APPLE VISIONOS (spatial computing)"
    mark "visionos"
    note "Design language: visionOS spatial — window nổi, ornaments, eye+hand pinch"
    note "Đọc: references/visionos.md + a11y-checklist.md"
  elif { [ -n "$PBX" ] && grep -qiE 'watchos|WKInterface|WatchKit' "$PBX" 2>/dev/null; } || \
       find . -maxdepth 6 -name "*.swift" ! -path "*/Pods/*" -exec grep -liE 'WKInterface|WatchKit|watchOS' {} + 2>/dev/null | head -1 | grep -q . || \
       { [ -n "$XCODE" ] && find . -maxdepth 4 -type d -iname "*watch*" | grep -q .; }; then
    echo "⌚ APPLE WATCHOS"
    mark "watchos"
    note "Design language: Glanceable UI — 1 màn 1 ý, crown scroll, complications"
    note "Đọc: references/watch.md"
  elif { [ -n "$PBX" ] && grep -qiE 'SDKROOT = macosx|platform macosx|com.apple.product-type.application.*macosx' "$PBX" 2>/dev/null; } || \
       { [ -f Package.swift ] && grep -qiE 'macos|macOS' Package.swift 2>/dev/null; }; then
    echo "💻 APPLE macOS"
    mark "macos"
    note "Design language: Apple HIG (macOS) — menu bar, toolbar, sidebar, window"
    note "Đọc: references/desktop.md (macOS section) + ios.md"
  elif [ -n "$XCODE" ] || [ -n "$PBX" ] || [ -f Podfile ] || [ -n "$SWIFT_FILES" ]; then
    echo ""
    echo "📱 APPLE iOS / iPadOS"
    mark "ios"
    note "Design language: Apple HIG — SwiftUI/UIKit, tab bar, nav stack, Dynamic Type"
    [ -d ios ] && note "Có thư mục ios/ → target iOS (có thể là RN/Flutter/Cordova)"
    # iPad hint: check for ipad target hoặc regular size class refs
    if [ -n "$PBX" ] && grep -qiE 'TARGETED_DEVICE_FAMILY.*2' "$PBX" 2>/dev/null; then
      note "TARGETED_DEVICE_FAMILY có '2' → hỗ trợ iPad → đọc thêm tablet.md"
    fi
    note "Đọc: references/ios.md (+ tablet.md nếu iPad) + a11y-checklist.md"
  fi
fi

# ---------- Android ----------
GRADLE=$(find . -maxdepth 4 \( -name "build.gradle" -o -name "build.gradle.kts" -o -name "settings.gradle" -o -name "settings.gradle.kts" \) 2>/dev/null | head -5)
MANIFEST=$(find . -maxdepth 5 -name "AndroidManifest.xml" 2>/dev/null | head -1)
if [ -n "$MANIFEST" ] || { [ -n "$GRADLE" ] && grep -rlqE 'com\.android\.(application|library)' $GRADLE 2>/dev/null; }; then
  echo ""
  if grep -rliE 'leanback|android\.software\.leanback' --include="*.xml" --include="*.gradle*" --exclude-dir=node_modules --exclude-dir=.git . 2>/dev/null | head -1 | grep -q .; then
    echo "📺 ANDROID TV (10-foot UI)"
    mark "android-tv"
    note "Design language: Leanback rows + D-pad focus + overscan safe margin"
    note "Đọc: references/tv.md"
  elif grep -rliE 'com\.google\.android\.wearable|wear-os|wearable' --include="*.gradle*" --include="*.xml" --exclude-dir=node_modules --exclude-dir=.git . 2>/dev/null | head -1 | grep -q .; then
    echo "⌚ WEAR OS"
    mark "wearos"
    note "Design language: Glanceable tiles + complications"
    note "Đọc: references/watch.md"
  else
    echo "🤖 ANDROID"
    mark "android"
    note "Design language: Material Design 3 — edge-to-edge, ripple, 48dp touch"
    [ -d android ] && note "Có thư mục android/ (RN/Flutter/Ionic project)"
    note "Đọc: references/android.md (+ tablet.md nếu tablet/foldable)"
  fi
fi

# ---------- Kotlin Multiplatform / Compose Multiplatform ----------
if [ -n "$GRADLE" ] && grep -rlqE 'kotlin.*multiplatform|compose.*multiplatform|org\.jetbrains\.compose' $GRADLE 2>/dev/null; then
  echo ""
  echo "🔀 KOTLIN MULTIPLATFORM / COMPOSE MULTIPLATFORM"
  mark "kmp"
  note "Design language: ADAPTIVE — expect/actual per platform"
  note "Đọc: references/platform-matrix.md + ios.md + android.md"
fi

# ---------- Desktop ----------
if ls *.sln *.csproj >/dev/null 2>&1 || find . -maxdepth 3 -name "*.csproj" 2>/dev/null | head -1 | grep -q .; then
  if grep -rlqE 'UseWPF|UseWindowsForms|WinUI|Microsoft\.UI\.Xaml' --include="*.csproj" --exclude-dir=node_modules --exclude-dir=.git . 2>/dev/null; then
    echo ""
    echo "🪟 WINDOWS DESKTOP (.NET — WPF/WinUI/WinForms)"
    mark "windows-desktop"
    note "Design language: Fluent Design — NavigationView, Mica, keyboard-first"
    note "Đọc: references/desktop.md"
  else
    echo ""
    echo "🖥️  DESKTOP .NET (loại chưa rõ WPF/WinUI)"
    mark "dotnet"
    note "Đọc: references/desktop.md — xác nhận framework với user"
  fi
fi
if [ -f Cargo.toml ] && grep -qiE 'gtk|tao|wry|slint|egui|iced|dioxus' Cargo.toml 2>/dev/null; then
  echo ""
  echo "🐧 RUST DESKTOP GUI"
  mark "rust-gui"
  note "Đọc: references/desktop.md (Linux section)"
fi
if [ -f CMakeLists.txt ] && grep -qiE 'qt|Qt' CMakeLists.txt 2>/dev/null; then
  echo ""
  echo "🖥️  QT DESKTOP"
  mark "qt"
  note "Đọc: references/desktop.md"
fi

# ---------- Electron / Tauri ----------
# Tìm cả subdir: electron-builder.yml, desktop/main.cjs, src-tauri/ ở depth ≤4
ELECTRON_HINT=$(find . -maxdepth 4 \( -name "electron-builder.yml" -o -name "electron-builder.json" -o -name "main.cjs" -path "*desktop*" -o -name "preload.cjs" \) ! -path "*/node_modules/*" 2>/dev/null | head -1)
if pkg_has_deep "electron" || pkg_has_deep "electron-builder" || pkg_has_deep "electron-vite" || [ -d electron ] || [ -n "$ELECTRON_HINT" ]; then
  echo ""
  echo "🖥️  ELECTRON desktop"
  mark "electron"
  note "Design language: web UI + desktop chrome (menu bar, shortcuts, window state)"
  note "Đọc: references/desktop.md + references/web.md"
fi
if pkg_has_deep "@tauri-apps/api" || pkg_has_deep "@tauri-apps/cli" || [ -d src-tauri ] || [ -f tauri.conf.json ] || find . -maxdepth 4 -name "tauri.conf.json" ! -path "*/node_modules/*" 2>/dev/null | head -1 | grep -q .; then
  echo ""
  echo "🦀 TAURI desktop"
  mark "tauri"
  note "Design language: web UI + desktop chrome (native backend Rust)"
  note "Đọc: references/desktop.md + references/web.md"
fi

# ---------- Flutter ----------
if [ -f pubspec.yaml ]; then
  echo ""
  if grep -qE 'flame|games' pubspec.yaml 2>/dev/null; then
    echo "🎮 FLUTTER GAME (xem pan-gaming nếu cần game rules)"
  else
    echo "🐦 FLUTTER app"
  fi
  mark "flutter"
  if [ -d ios ] || [ -d android ]; then mark "flutter-multi"; fi
  note "Design language: ADAPTIVE — Material widgets Android / Cupertino iOS"
  grep -qE 'cupertino' pubspec.yaml && note "Có flutter_cupertino → nghiêng iOS style"
  note "Đọc: references/platform-matrix.md + ios.md + android.md"
fi

# ---------- React Native / Expo ----------
if pkg_has "react-native" || pkg_has "expo" || { [ -f app.json ] && grep -q '"expo"' app.json 2>/dev/null; }; then
  [ -z "$MULTI" ] && {
    echo ""
    echo "📱 REACT NATIVE / EXPO"
    mark "react-native"
    note "Design language: ADAPTIVE — Material trên Android, HIG-style trên iOS"
    note "Đọc: references/platform-matrix.md + ios.md + android.md + tablet.md"
  }
fi

# ---------- Web ----------
# WEB_STRONG: chắc chắn là web app (config/index.html/css)
# WEB_WEAK: chỉ có lib UI chung (react/vue...) — có thể là RN/desktop hybrid
WEB_STRONG=0; WEB_WEAK=0
WEB_FRAMEWORK=""
if [ -f index.html ] || find . -maxdepth 3 -name "*.html" ! -path "*/node_modules/*" 2>/dev/null | head -1 | grep -q .; then
  WEB_STRONG=1
fi
for cfg in vite.config.js vite.config.ts vite.config.mjs next.config.js next.config.mjs nuxt.config.ts nuxt.config.js astro.config.mjs svelte.config.js remix.config.js angular.json; do
  [ -f "$cfg" ] && { WEB_STRONG=1; WEB_FRAMEWORK="$cfg"; }
done
if [ -f package.json ]; then
  for fw in next nuxt @sveltejs/kit svelte astro @angular/core @remix-run/react gatsby; do
    pkg_has "$fw" && { WEB_STRONG=1; WEB_FRAMEWORK="$WEB_FRAMEWORK ${fw#@}"; }
  done
  for fw in react react-dom vue solid-js preact lit; do
    pkg_has "$fw" && { WEB_WEAK=1; WEB_FRAMEWORK="$WEB_FRAMEWORK ${fw#@}"; }
  done
fi
if find . -maxdepth 4 \( -name "*.css" -o -name "*.scss" -o -name "*.less" \) ! -path "*/node_modules/*" 2>/dev/null | head -1 | grep -q .; then
  WEB_STRONG=1
fi

# RN/Expo/mobile-shell có react dep nhưng không phải web app
RN_PRESENT=0
{ pkg_has "react-native" || pkg_has "expo" || [ -n "$MULTI" ] || [ $CAPACITOR -eq 1 ] || [ $IONIC -eq 1 ]; } && RN_PRESENT=1

WEB_SIGNAL=0
[ $WEB_STRONG -eq 1 ] && WEB_SIGNAL=1
{ [ $WEB_WEAK -eq 1 ] && [ $RN_PRESENT -eq 0 ]; } && WEB_SIGNAL=1

if [ $WEB_SIGNAL -eq 1 ]; then
  echo ""
  echo "🌐 WEB (responsive)${WEB_FRAMEWORK:+ — frameworks:$WEB_FRAMEWORK}"
  mark "web"
  # design system hints
  if pkg_has "tailwindcss"; then note "Tailwind CSS detected → đọc tailwind.config"; fi
  if pkg_has "@mui/material" || pkg_has "@material/web"; then note "Material Design web → theo Material 3 web"; fi
  if pkg_has "antd"; then note "Ant Design detected"; fi
  if pkg_has "@fluentui/react-components" || pkg_has "@fluentui/react"; then note "Fluent UI React detected"; fi
  if pkg_has "@carbon/react"; then note "Carbon Design System detected"; fi
  if pkg_has "shadcn" || [ -d components/ui ]; then note "shadcn/ui detected → components/ui/"; fi
  note "Design language: THEO design system repo đang dùng — KHÔNG tự đổi DS"
  note "Đọc: references/web.md — responsive, a11y, tokens, perf"
fi

# ---------- Kết luận ----------
echo ""
if [ $FOUND -eq 0 ]; then
  echo "❓ Không detect được platform UI."
  echo "   KHÔNG đoán mò — hỏi user: target là web / iOS / Android / desktop /"
  echo "   tablet / watch / visionOS / TV / cross-platform?"
  echo "   Rồi đọc references/platform-matrix.md để chọn design language."
  exit 2
fi

echo "=== Kết luận ==="
echo "Platforms detect được:${PLATFORMS}"
echo ""
echo "1. Đọc references/platform-matrix.md → xác nhận design language"
echo "2. Đọc file reference theo platform (ios.md/android.md/web.md/...)"
echo "3. Đọc references/a11y-checklist.md — WCAG 2.2 AA bắt buộc"
echo "4. Viết/sửa UI theo rules/RULES.md (U01–U10)"
echo "5. Verify: a11y-audit.sh + ui-lint.sh trên file đã sửa"
exit 0
