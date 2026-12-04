# Desktop UI/UX Reference — Windows / macOS / Linux

> last-verified: 2026-12 (review định kỳ 6 tháng — xem PLAN.md)

> Desktop app: native (WinUI/WPF/AppKit/GTK/Qt) hoặc cross-platform
> shell (Electron, Tauri, .NET MAUI). Last verified: 2025.

## 1. Chọn framework theo OS đích

| OS | Native ưu tiên | Cross-platform chấp nhận |
|----|---------------|--------------------------|
| Windows | WinUI 3 > WPF > WinForms | Electron, Tauri, Flutter Desktop |
| macOS | SwiftUI > AppKit | Electron, Tauri, Flutter |
| Linux | GTK4/libadwaita (GNOME), Qt/KDE | Electron, Tauri, Flutter |

Quy tắc: **Electron/Tauri chỉ khi cần share code với web** — UI phải
vẫn tuân thủ desktop convention (menu bar, shortcuts, window state),
không phải "web page trong khung".

## 2. Desktop vs mobile — khác biệt căn bản

| Khía cạnh | Desktop | Mobile |
|-----------|---------|--------|
| Input | Mouse precision + keyboard-first | Touch, thumb zone |
| Navigation | Menu bar, sidebar, tabs, multi-window | Tab bar, stack, single window |
| Information density | Cao — nhiều cột, ít padding | Thoáng — padding lớn, 1 cột |
| Hover | Có — tooltip, preview, hover state | Không |
| Context | Right-click context menu phổ biến | Long-press ít dùng hơn |
| Window | Resizable, min/max/close, persist state | Fixed orientation thường |
| Keyboard | Shortcuts (`Ctrl/Cmd+S`), menu mnemonic | Gần như không |

**CẤM trên desktop:** bottom tab bar, hamburger-only navigation, touch-
target 44pt spacing, swipe gestures không có tương đương keyboard,
mobile-style full-screen modal cho mọi thứ.

## 3. Windows — Fluent Design

- NavigationView: left nav cho app nhiều section (giống VS Code).
- Mica/Acrylic backdrop cho chrome; content trên surface rõ ràng.
- Keyboard shortcuts hiển thị trong tooltips/menu (`Ctrl+S`).
- Title bar custom phải giữ snap layouts, minimize/max/close đúng vị trí.
- Settings theo Windows convention (Settings home + search).

## 4. macOS — Apple HIG (desktop variant)

- **Menu bar** bắt buộc app menu (App name → About/Preferences/Quit ⌘Q).
- Toolbar dưới title bar; traffic lights (đỏ vàng xanh) góc trái —
  đừng đặt content đè lên.
- Sidebar source list cho navigation (Mail/Finder pattern).
- `⌘` shortcuts; context menu right-click/Control-click.
- Vibrancy/sidebar material; window resize, full-screen, Mission Control.
- Preferences = `⌘,` mở Settings window, KHÔNG phải tab trong main window.

## 5. Linux

- Tôn trọng DE: GNOME → libadwaita Adwaita style; KDE → Breeze.
- Đừng ép Windows look lên Linux (hay ngược lại).
- AppImage/Flatpak convention; icon theme-aware (symbolic icons).

## 6. Cross-platform desktop (Electron/Tauri)

- Native menu bar (hoặc in-app menu hợp lý khi frameless).
- Window state persistence: size/position/maximized → lưu local.
- Shortcuts: `Ctrl` trên Win/Linux, `Cmd` trên macOS — detect platform,
  KHÔNG hardcode 1 phím.
- Deep links (`app://` protocol), file association, drag-drop file vào app.
- Auto-update mechanism (electron-updater/Squirrel/Tauri updater).
- Security: contextIsolation, không `nodeIntegration`, CSP —
  (đây là phần pan-security lo, pan-uiux chỉ nhắc UI implications).

## 7. Window & chrome

- Min size hợp lý — content không được vỡ dưới min.
- Default size theo content, không quá lớn.
- Unsaved changes: hỏi trước khi đóng (`beforeunload`/native dialog).
- Multi-window: chỉ khi user benefit (document-based apps).

## 8. Desktop-specific UX patterns

- **Density**: desktop user expect information-dense — table nhiều cột,
  toolbar actions, không phải card to cho mọi thứ.
- **Power user**: keyboard shortcuts cho action lặp; command palette
  (⌘K) là bonus lớn.
- **Hover preview**: tooltip giàu thông tin, preview on hover cho
  thumbnails/links.
- **Drag & drop**: file vào app, reorder trong list — phải có keyboard
  alternative.
- **Status bar**: bottom bar cho progress/position/count — desktop idiom.

## 9. States & feedback (desktop)

- Progress: status bar + progress trong toolbar; không full-screen
  spinner cho background task.
- Long task: background + notification khi xong (user có thể tiếp tục).
- Errors: inline + log window; crash → error reporter có consent.
- Empty workspace: illustration + "Create new..." CTA + recent files.

## 10. Checklist desktop

- [ ] Menu bar/NavigationView/sidebar đúng OS convention
- [ ] Keyboard shortcuts đầy đủ + hiển thị trong menu/tooltip
- [ ] Right-click context menu ở chỗ user expect
- [ ] Window state persist, min size không vỡ
- [ ] Unsaved-changes guard
- [ ] `Cmd` vs `Ctrl` detect đúng platform
- [ ] Không mobile idiom (bottom nav, hamburger-only, touch spacing)
- [ ] Hover states + tooltips
- [ ] File drag-drop + deep link hoạt động
