# Platform Matrix — chọn design language theo platform

> last-verified: 2026-12 (review định kỳ 6 tháng — xem PLAN.md)

> Bảng quyết định nhanh. Chi tiết từng platform ở file reference riêng.
> Nguyên tắc: **native idiom > custom > cross-platform compromise**.

## Bảng tổng

| Platform | Design language | Component chính | Navigation chuẩn | Input chính | File ref |
|----------|----------------|------------------|------------------|-------------|----------|
| **Web (responsive)** | Theo design system repo đang dùng; mặc định đề xuất: Tailwind + shadcn/ui (custom) hoặc Material Web / Fluent / Carbon nếu enterprise | Button/Card/Dialog/Form/Table theo DS | Top nav / sidebar cho app; breadcrumb cho deep hierarchy | Mouse+keyboard, hover states, focus ring | `web.md` |
| **iOS / iPadOS** | **Apple HIG** | SwiftUI views, SF Symbols, system materials | Tab bar (≤5), navigation stack push/pop, sheet/modal | Touch, swipe-back gesture, long-press context menu, Dynamic Type | `ios.md` |
| **Android** | **Material Design 3** | Compose Material3, Material You dynamic color | Navigation bar/bottom nav, Navigation component, drawer | Touch 48dp, ripple, edge-to-edge + gesture nav | `android.md` |
| **macOS desktop** | **Apple HIG (macOS)** | SwiftUI/AppKit, toolbar, sidebar ( NSSplitView ) | Menu bar + toolbar + sidebar; window-based | Mouse+keyboard, right-click context, hover | `desktop.md` |
| **Windows desktop** | **Fluent Design** | WinUI 3 / WPF / Electron+Fluent | Ribbon/NavigationView (left nav), tabs | Mouse+keyboard, right-click, keyboard shortcuts hiển thị | `desktop.md` |
| **Linux desktop** | libadwaita (GNOME) / KDE HIG / Qt | Platform widget set | Theo DE convention | Mouse+keyboard | `desktop.md` |
| **Tablet (iPadOS)** | HIG + adaptive: regular width → sidebar+multi-column; compact → iPhone-like | UISplitView, columns | Sidebar collapsible, drag-drop | Touch + pointer/keyboard có thể | `tablet.md` |
| **Android tablet/foldable** | Material 3 adaptive: list-detail, supporting pane | NavigationSuiteScaffold | Rail (medium width) / drawer (expanded) | Touch, hinge-aware layout | `tablet.md` |
| **watchOS** | watchOS HIG | SwiftUI watch views, complications | Page/tab đơn giản, digital crown scroll | Crown, tap, raise-to-wake | `watch.md` |
| **Wear OS** | Wear OS (Material-ish, tile) | Tiles, complications | Tiles swipe, single-hand | Touch nhỏ, crown | `watch.md` |
| **visionOS** | visionOS spatial | Windows (volumetric), ornaments | Windows floating, app icons spatial | Eye+hand pinch, voice | `visionos.md` |
| **Android TV / tvOS** | 10-foot UI | Leanback rows, focus highlight | D-pad up/down/left/right, sideload rows | Remote D-pad, focus-visible bắt buộc | `tv.md` |
| **Flutter / RN / KMP** | **Adaptive theo OS**: Material widgets trên Android, Cupertino trên iOS — hoặc custom DS thống nhất nếu design yêu cầu | Tuỳ framework | Tuỳ platform đích | Tuỳ platform | `platform-matrix.md` (mục cross-platform) |
| **Electron/Tauri desktop** | Web UI + desktop chrome: menu bar native, shortcuts, window state persistence | Web components + native menu | Native menu + in-app nav | Mouse+keyboard | `desktop.md` + `web.md` |

## Decision tree

```
Project có *.xcodeproj / ios/ dir?
├─ Có watchOS target?          → watch.md (glanceable trước)
├─ Có visionOS target?         → visionos.md (spatial)
├─ Có macOS target?            → desktop.md (macOS HIG)
└─ iOS/iPadOS                  → ios.md (+ tablet.md nếu iPad)

Có build.gradle(com.android) / AndroidManifest.xml?
├─ Có wear/ hoặc TV leanback?  → watch.md / tv.md
├─ minSdk/tablet config?       → android.md + tablet.md
└─ Android phone               → android.md

Có electron/tauri?             → desktop.md + web.md
Có pubspec.yaml / expo / RN?   → cross-platform: hỏi OS đích chiếm đa số
Còn lại (html/vite/next...)?   → web.md
Không detect được?             → HỎI USER
```

## Nguyên tắc adaptive cho cross-platform

1. **Nếu app chạy cả iOS+Android**: ưu tiên platform-adaptive —
   iOS dùng HIG idiom (swipe-back, SF Symbols style), Android dùng
   Material (ripple, FAB, bottom nav). Cùng brand, khác idiom.
2. **Nếu design system riêng (custom brand)**: vẫn tuân thủ *layout
   convention* và *interaction idiom* của platform — chỉ màu/font/logo
   là brand. Material You / HIG đều cho phép custom theme.
3. **Desktop**: không bao giờ dùng bottom tab bar hay hamburger-only nav;
   luôn có menu bar/sidebar/toolbar phù hợp OS.
4. **Watch/TV/visionOS**: nếu app chỉ là "port" của phone UI → sai.
   Mỗi platform có information density và input method riêng.

## Mật độ thông tin theo platform (information density)

| Platform | Density | Lý do |
|----------|---------|-------|
| Watch | Rất thấp — 1 màn 1 ý chính | Glance <2 giây |
| Phone | Trung bình — thumb zone ưu tiên | One-hand use |
| Tablet | Cao hơn phone — multi-pane | Screen lớn hơn, vẫn touch |
| Desktop | Cao — nhiều cột, keyboard-first | Mouse precision, multi-window |
| TV | Thấp-nhưng-rộng — 10-foot, focus rõ | Đọc từ xa 3m |
| VisionOS | Vừa — spatial depth thay density | Depth là kênh thông tin mới |

## Font & type scale gợi ý

| Platform | Font hệ thống | Scale gốc |
|----------|---------------|-----------|
| iOS | SF Pro + Dynamic Type | Large Title 34pt → Caption 12pt |
| Android | Roboto / Google Sans (M3 type scale) | Display → Label |
| macOS | SF Pro | tương tự iOS |
| Windows | Segoe UI Variable | 10 step type ramp Fluent |
| Web | System stack hoặc webfont có subset | 1.25 ratio, base 16px |
| Watch | SF Compact / Roboto Condensed | Rất lớn, ít size |
