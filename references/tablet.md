# Tablet UI/UX Reference — iPadOS / Android tablet / Foldable

> last-verified: 2026-12 (review định kỳ 6 tháng — xem PLAN.md)

> Tablet = "phone UI stretched" là sai lầm phổ biến nhất. Tablet có
> diện tích đủ cho **multi-pane adaptive layout**. Last verified: 2025.

## 1. Nguyên tắc: adaptive, không phải scale

- Tablet KHÔNG phải phone to — là form factor riêng với size class
  riêng (iPadOS regular width, Android sw ≥600dp/840dp).
- Layout phải **adapt theo available width**, không theo device name.
- Cùng app chạy phone+tablet: dùng size class / window size class /
  window width breakpoints — KHÔNG check `isTablet` rồi fork UI.

## 2. iPadOS — HIG adaptive

| Width class | Pattern |
|-------------|---------|
| Compact (portrait nhỏ, slide-over) | Giống iPhone: stack, tab bar |
| Regular width | **Sidebar + content** (`NavigationSplitView`) hoặc **master-detail 2 cột** |

- `NavigationSplitView`: sidebar (navigation) + content + detail —
  3 cột khi cần (Mail pattern).
- Drag & drop giữa cột là killer feature iPad — tận dụng.
- Pencil: nếu support — hover preview, drawing canvas, precision
  selection; nếu không support thì đừng giả Pencil UI.
- Pointer + keyboard: iPad user có trackpad — hover effects,
  right-click, ⌘ shortcuts bắt buộc như macOS.
- Multitasking: app phải hoạt động trong Split View (1/3, 1/2 screen)
  và Stage Manager free-form window — test mọi width.
- Tab bar trong regular width → chuyển sang sidebar hoặc top tab.

## 3. Android tablet — Material 3 adaptive

| Window width | Navigation component |
|--------------|---------------------|
| <600dp | Bottom Navigation Bar |
| 600–840dp | **Navigation Rail** (icon+label dọc) |
| ≥840dp | **Persistent Drawer** hoặc NavigationSuiteScaffold auto |

- `NavigationSuiteScaffold` tự đổi nav theo width — dùng nó.
- List-detail: `ListDetailPaneScaffold` — list trái, detail phải
  (Settings pattern).
- Supporting pane thứ 3 khi width ≥1200dp.
- Foldable: hinge-aware — `BoxWithConstraints`, tránh content dưới
  hinge; posture (tabletop/half-opened) nếu relevant.
- Flex mode: layout reflow khi gập/mở — không assume orientation.

## 4. Layout patterns tablet nên dùng

- **Master-detail**: list → detail (mail, notes, settings).
- **Multi-column**: dashboard widgets, photo gallery grid adaptive
  (column count theo width: 2→4→6→8).
- **Canvas + inspector**: design tools, editors — tool palette trái,
  canvas giữa, inspector phải.
- **Split view aware**: nội dung phải đọc được ở 320dp (1/3 screen).

## 5. Input đa dạng

- Touch + trackpad/mouse + keyboard đồng thời — design cho cả 3.
- Keyboard shortcuts trên tablet (có keyboard attach) — giống desktop.
- Stylus: nếu support, thêm precision features; đừng block touch khi stylus.

## 6. Tránh

- Phone layout căn giữa với margin lớn 2 bên ("letterbox") — lãng phí.
- Bottom tab bar chiếm đáy trong khi có thể dùng rail/sidebar.
- Modal chiếm full width — tablet modal nên sized hợp lý (form,
  settings) hoặc full cho media viewer.
- Assume luôn landscape — tablet xoay dọc/ngang đều phổ biến.

## 7. Checklist tablet

- [ ] Layout adapt theo width class, không hardcode "tablet layout"
- [ ] iPad: NavigationSplitView/sidebar ở regular width
- [ ] Android: NavigationSuiteScaffold rail/drawer đúng width
- [ ] Multi-pane: list-detail hoạt động
- [ ] Split View / freeform window: không vỡ ở width nhỏ
- [ ] Orientation change: state giữ nguyên
- [ ] Pointer/keyboard/trackpad support (iPad + Android DeX)
- [ ] Foldable hinge không che content
- [ ] Drag-drop giữa pane hoạt động
