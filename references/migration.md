# Platform Migration Checklist — pan-uiux

> last-verified: 2026-12 (review định kỳ 6 tháng — xem PLAN.md)

> Chuyển UI từ platform này sang platform khác. Nguyên tắc: **không
> "copy UI" — "dịch ngữ nghĩa"**. Giữ brand + content + flows;
> thay idiom theo platform đích.

## Web → Mobile (iOS/Android)

| Web có | Mobile tương đương | Lưu ý |
|--------|-------------------|-------|
| Top nav bar | Tab bar (≤5) hoặc nav stack | Bottom nav phổ biến hơn top nav |
| Sidebar | Drawer (Android) / tab+modal (iOS) | Sidebar không tồn tại trên phone |
| Hover tooltip | Long-press context menu | Không có hover trên touch |
| Right-click menu | Long-press / swipe action | — |
| Dense table | Card list / stacked layout | Table ngang không fit phone |
| Multi-column form | Single-column scroll | — |
| Keyboard shortcuts | Không có (trừ external kb) | Bỏ hoặc gesture thay thế |
| Pagination | Infinite scroll / load more | — |
| Modal dialog | Bottom sheet (Android) / sheet (iOS) | Full-screen modal cho flow dài |
| Font 14px | Tối thiểu ~17pt body iOS / 16sp Android | Touch target ≥44/48 |

**Checklist:**
- [ ] Touch target mọi interactive ≥44pt/48dp
- [ ] Safe area (notch, home indicator, status bar)
- [ ] Không hover-dependent action
- [ ] Gesture chuẩn: swipe-back, pull-to-refresh, swipe actions
- [ ] States đủ (loading/empty/error/offline) — mobile hay mất mạng
- [ ] Permission asks contextual (camera/location/notification)
- [ ] Performance: list virtualize, ảnh lazy + đúng size

## iOS ↔ Android (style conversion)

| iOS (HIG) | Android (Material 3) |
|-----------|---------------------|
| Tab bar icons-only | Bottom nav icon+label, badge |
| Navigation stack push | Navigation component + predictive back |
| `.sheet` modal | `ModalBottomSheet` / `AlertDialog` |
| SF Symbols | Material Symbols |
| Grouped list (inset) | Material list với dividers/elevation |
| Segmented control | `SingleChoiceSegmentedButtonRow` / tabs |
| Alert `.alert` | `AlertDialog` |
| Haptic light/medium/heavy | `VibrationEffect` / `LocalHapticFeedback` |
| Dynamic Type | Font scale hệ thống (sp) |
| System blue accent | `colorScheme.primary` (dynamic color) |

**Nguyên tắc:** giữ flows + content + brand color; thay component +
idiom. Không bê pixel iOS sang Android.

## Mobile → Desktop

| Mobile có | Desktop tương đương |
|-----------|---------------------|
| Bottom tab bar | Sidebar trái hoặc top nav |
| Hamburger menu | NavigationView/menu bar luôn visible |
| Swipe gesture | Button/menu/shortcut rõ ràng |
| Full-screen modal | Dialog sized hợp lý / panel |
| Pull-to-refresh | Refresh button/F5 |
| Touch spacing 44pt | Density cao hơn, padding vừa phải |
| Single column | Multi-column/dashboard layout |
| On-screen keyboard | Hardware keyboard shortcuts (⌘K palette) |

**Checklist:**
- [ ] Menu bar/app menu theo OS (macOS ⌘, Windows hamburger→nav)
- [ ] Keyboard shortcuts cho action lặp + hiển thị trong menu
- [ ] Right-click context menu ở chỗ expect
- [ ] Window state persist, resizable, min size
- [ ] Hover states + tooltips
- [ ] Không mobile idiom sót lại

## Phone → Tablet

- [ ] Layout adapt theo width class, không "phone UI căn giữa"
- [ ] Master-detail / multi-pane khi width đủ
- [ ] Navigation: tab bar → sidebar/rail (iPadOS/Android tablet)
- [ ] Split View / freeform window không vỡ
- [ ] Pointer/keyboard/trackpad support

## Phone → Watch / TV / visionOS

**Đây là rewrite, không phải port.** Glanceable/10-foot/spatial có
information density và input hoàn toàn khác — xem `watch.md`, `tv.md`,
`visionos.md`. Chỉ giữ: brand, data model, 1-2 flow cốt lõi.

## Automotive / Kiosk / e-ink

Xem `devices.md` — mỗi form factor có guideline riêng (driver
distraction, ambient, grayscale...). Đặc biệt automotive: template
bắt buộc, không custom layout.

## Quy trình migration chuẩn

1. `platform-detect.sh` project đích → đọc reference platform đích.
2. Liệt kê flows hiện có → map sang pattern platform đích (bảng trên).
3. Giữ design tokens brand; thay semantic tokens theo platform.
4. Viết lại navigation trước (khung xương), rồi từng màn.
5. Verify: a11y-audit + ui-lint + test trên device thật.
