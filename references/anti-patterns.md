# UI Anti-Patterns Catalog

> last-verified: 2026-12 (review định kỳ 6 tháng — xem PLAN.md)

> Các lỗi UI/UX AI agent hay sinh ra nhất — "đã gặp thật". Mỗi mục:
> pattern → vì sao xấu → cách đúng. Dùng khi review hoặc khi agent
> tự kiểm tra output của mình. Last verified: 2025.

## A. Platform mismatch (hay gặp nhất)

| # | Anti-pattern | Vì sao xấu | Cách đúng |
|---|--------------|-----------|-----------|
| A1 | Bottom tab bar trong desktop admin app | Desktop không có thumb zone; user expect sidebar/menu | Sidebar trái hoặc top nav (desktop.md) |
| A2 | Hamburger menu-only trên desktop | Giấu navigation chính — desktop có chỗ cho nav thường trực | NavigationView/sidebar luôn visible |
| A3 | iOS-style swipe-back giả trên Android | Android có predictive back gesture thật; custom phá nó | Dùng navigation component chuẩn |
| A4 | Material FAB trên app iOS-native | User iOS không expect FAB; HIG không có FAB | iOS dùng toolbar + prominent button |
| A5 | Watch app = phone UI thu nhỏ | Glanceable <2s; text nhỏ không đọc được trên cổ tay | 1 màn 1 ý, crown scroll, complications |
| A6 | visionOS app = window 2D fullscreen | Phí spatial; gây khó chịu, không dùng depth | Spatial window + ornaments, eye+hand input |
| A7 | TV app cần mouse/touch | TV chỉ có D-pad; không focus = không dùng được | Focus-visible + D-pad navigation bắt buộc |

## B. Accessibility failures

| # | Anti-pattern | Vì sao xấu | Cách đúng |
|---|--------------|-----------|-----------|
| B1 | `<div onClick>` thay `<button>` | Không keyboard accessible, không announce role | `<button>` hoặc role+tabindex+key handlers |
| B2 | Icon-only button không label | Screen reader đọc "button" trống | `aria-label` / accessibilityLabel |
| B3 | Placeholder làm label duy nhất | Biến mất khi gõ → user quên field là gì | Label luôn hiển thị |
| B4 | Error chỉ bằng màu đỏ | Mù màu không phân biệt; screen reader không biết | Icon + text + `aria-live`/`aria-describedby` |
| B5 | `outline: none` không thay thế | Keyboard user mất hoàn toàn vị trí focus | `:focus-visible` ring rõ ≥2px |
| B6 | `user-scalable=no` trong viewport | Chặn zoom = WCAG fail trực tiếp | Bỏ nó; design chịu được zoom |
| B7 | Touch target 24–32px trên mobile | Ngón tay miss liên tục | ≥44pt iOS / ≥48dp Android |
| B8 | Animation không check reduced-motion | Gây motion sickness cho user nhạy cảm | `prefers-reduced-motion` + platform equivalent |

## C. Design/token failures

| # | Anti-pattern | Vì sao xấu | Cách đúng |
|---|--------------|-----------|-----------|
| C1 | Hex `#3b82f6` rải rác 20 file | Đổi brand = sửa 20 chỗ; không dark mode được | Semantic tokens, đổi 1 chỗ |
| C2 | Mỗi component một border-radius khác | Nhìn "rời rạc", thiếu hệ thống | Radius scale nhất quán |
| C3 | `!important` để thắng specificity | Technical debt; specificity war | Fix specificity/token đúng cách |
| C4 | Magic px: padding 13px, margin 27px | Không rhythm, không scale | Spacing scale 4/8pt |
| C5 | Font-size 10–11px "cho vừa" | Không đọc được, đặc biệt người lớn tuổi | Tối thiểu 12px web / 11pt iOS caption |
| C6 | Dark mode = invert màu từng chỗ | Shadow/contrast sai; ảnh lóa | Semantic surface tokens |

## D. State & flow failures

| # | Anti-pattern | Vì sao xấu | Cách đúng |
|---|--------------|-----------|-----------|
| D1 | Chỉ có happy path | API lỗi = màn trắng; user không biết làm gì | Đủ 5 states: loading/empty/error/offline/success |
| D2 | Spinner full-screen cho mọi load | User mất context, không biết đang load cái gì | Skeleton giữ layout + spinner chỉ cho action nhỏ |
| D3 | Empty state = text trống "No data" | Không hướng dẫn user làm gì tiếp | Illustration + giải thích + CTA |
| D4 | Form submit lỗi → reset form | User mất hết data đã nhập | Giữ data, highlight field lỗi |
| D5 | Destructive action không confirm | Xóa nhầm = mất data vĩnh viễn | Confirm nói rõ hậu quả, hoặc undo |
| D6 | Loading giả (fake progress) | User phát hiện progress không correlate → mất trust | Determinate thật hoặc indeterminate trung thực |

## E. Responsive & layout failures

| # | Anti-pattern | Vì sao xấu | Cách đúng |
|---|--------------|-----------|-----------|
| E1 | Fixed width 1200px+ container | Vỡ trên mobile/tablet | max-width + min-width hợp lý, fluid |
| E2 | "Letterbox" phone UI giữa tablet | Lãng phí 60% màn hình | Adaptive multi-pane theo width class |
| E3 | Quên safe-area / notch / home indicator | Content bị che hoặc floating kỳ lạ | `env(safe-area-inset-*)` / SwiftUI safeArea / WindowInsets |
| E4 | Orientation change mất state | User rotate = mất form đang nhập | `rememberSaveable` / ViewModel / configChanges |
| E5 | Foldable: content dưới hinge | Hinge che nội dung chính | BoxWithConstraints + hinge-aware padding |

## F. Motion failures

| # | Anti-pattern | Vì sao xấu | Cách đúng |
|---|--------------|-----------|-----------|
| F1 | `transition: all 0.5s` | Animate cả layout property → jank | Chỉ transform/opacity, liệt kê property |
| F2 | Parallax/auto-play nặng trên mobile | Pin tụt, frame drop | Tắt trên mobile/reduced-motion |
| F3 | Animation block interaction | User click không ăn vì đang animate | Animation không chặn input |
| F4 | Mọi thứ fade-in stagger 200ms | List 50 item = 10s mới hiện hết | Stagger ≤50ms/item hoặc không stagger list dài |

## G. Content & i18n failures

| # | Anti-pattern | Vì sao xấu | Cách đúng |
|---|--------------|-----------|-----------|
| G1 | Hardcode "Submit"/"Cancel" trong JSX | Không dịch được; tiếng Việt app mà nút tiếng Anh | String resources + i18n framework |
| G2 | Giả định tên người 1 từ | "Hello {firstName}" vỡ với tên Tây nhiều từ | Không chèn tên vào giữa câu |
| G3 | Text cắt bằng fixed width | Tiếng Đức +30% → "…" mất nghĩa | min-height + wrap, không fixed height cho text |
| G4 | Date/currency format cứng | Sai locale (dd/mm vs mm/dd, $ vs €) | Intl API / platform formatter |
| G5 | Icon-only không text trong form | Ambiguous — icon nào là "delete"? | Icon + label, hoặc tooltip rõ |

## Cách dùng catalog này

- **Khi review**: đối chiếu findings với mã (A1, B3...) trong report.
- **Khi tự viết UI**: trước khi xong, scan nhanh list — đặc biệt A
  (platform), B (a11y), D (states) là 3 nhóm hay sót nhất.
- **Khi thấy pattern mới**: thêm vào catalog + cân nhắc thành rule
  trong `rules/RULES.md` nếu đủ phổ biến.
