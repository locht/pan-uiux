# Accessibility Checklist — WCAG 2.2 AA

> last-verified: 2026-12 (review định kỳ 6 tháng — xem PLAN.md)

> Áp dụng cho MỌI platform. Script `a11y-audit.sh` bắt heuristic;
> checklist này cho review thủ công. Last verified: WCAG 2.2 (2023).

## 1. Perceivable

- **Contrast**: text ≥4.5:1 (normal), ≥3:1 (large ≥18pt/14pt bold);
  UI components & focus indicator ≥3:1. Dùng contrast checker —
  đừng đoán.
- **Text alternative**: mọi `<img>` có `alt` (empty alt cho decorative);
  icon-only button có `aria-label`/accessible name.
- **Media**: video có caption; audio-only có transcript.
- **Color không phải tín hiệu duy nhất**: lỗi form không chỉ đỏ —
  icon + text; chart có pattern/label ngoài màu.
- **Resize/text spacing**: text resize 200% không mất content;
  line-height 1.5×, letter-spacing 0.12×, word-spacing 0.16× OK.

## 2. Operable

- **Keyboard**: mọi function dùng được không mouse — Tab order hợp lý,
  không keyboard trap, Esc đóng modal.
- **Focus visible**: indicator rõ ≥2px; KHÔNG `outline:none` trần.
- **Target size**: ≥24×24 CSS px minimum (WCAG 2.2 AA mới), khuyến nghị
  44px; spacing đủ nếu nhỏ hơn.
- **Dragging alternatives**: drag-drop có single-pointer/click
  alternative (WCAG 2.5.7).
- **Timeouts**: user extend/turn off time limit; warning trước expire.
- **Seizure**: không flash >3 lần/giây.
- **Navigation**: skip link, headings đúng thứ tự, landmark regions,
  page title mô tả.

## 3. Understandable

- **Language**: `lang` attribute đúng; content khác ngôn ngữ có
  `lang` riêng.
- **Predictable**: navigation consistent; không đổi context bất ngờ
  (auto-redirect, auto-submit).
- **Input assistance**: error message nói rõ lỗi + cách sửa;
  labels/persistent instructions; suggestion cho error.
- **Redundant entry**: không bắt nhập lại thông tin đã có.

## 4. Robust

- **Valid HTML**: parse được; ARIA dùng đúng (role/state/property).
- **Name/role/value**: custom component expose đúng semantics —
  `<div onclick>` KHÔNG phải button; dùng `<button>` hoặc role+tabindex+keys.
- **Status messages**: loading/error/toast announce qua
  `aria-live`/live region.

## 5. Platform-specific a11y

| Platform | Tool check | Điểm riêng |
|----------|-----------|------------|
| Web | axe DevTools, Lighthouse, keyboard-only | Focus order, skip links, ARIA |
| iOS | Accessibility Inspector, VoiceOver | Dynamic Type, VoiceOver labels, Reduce Motion |
| Android | Accessibility Scanner, TalkBack | contentDescription, traversal, font scale |
| Desktop | OS a11y tools (Narrator/NVDA/VoiceOver) | Keyboard nav, high contrast theme |
| Watch/TV | OS settings | Glanceable, focus visible trên TV |

## 6. Quy trình a11y bắt buộc

1. **Từ đầu**: semantic HTML/native component trước — a11y miễn phí.
2. **Dev check**: keyboard-only pass + screen reader spot check.
3. **Pre-merge**: axe/Lighthouse scan (web), Accessibility Scanner (Android).
4. **Release**: test với user thật khi có thể — automated chỉ bắt ~30–40%.

## 7. Anti-patterns thường gặp (script sẽ flag)

- `<img>` không alt; `<div>`/`<span>` click handler không keyboard
- `outline: none` không thay thế; contrast < 4.5:1
- Placeholder làm label duy nhất; error chỉ bằng màu đỏ
- `tabindex` > 0; modal không trap focus / không Esc
- Auto-play media có tiếng; marquee/ticker không pause được
- Touch target < 24px web / < 44pt iOS / < 48dp Android
- Icon-only button không label; form field không associated label
- Animation không tôn trọng prefers-reduced-motion
