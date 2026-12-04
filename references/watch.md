# Watch UI/UX Reference — watchOS / Wear OS

> last-verified: 2026-12 (review định kỳ 6 tháng — xem PLAN.md)

> Watch UI là bài test khắc nghiệt nhất của "less is more". Glanceable
> trong <2 giây, one-hand, on-wrist. Last verified: 2025.

## 1. Nguyên tắc glanceable

- **1 màn = 1 ý chính.** Mỗi complication/screen trả lời 1 câu hỏi.
- Không paragraph — tối đa vài từ + 1 số liệu/icon.
- User xem trong lúc đi lại, không đọc kỹ — hierarchy phải obvious.
- Always-on display: thiết kế cho cả dimmed state (red numbers mode).

## 2. Layout constraints

- Screen nhỏ (40–45mm): text phải lớn, ít element.
- Content scroll theo chiều dọc (digital crown hoặc swipe).
- Bottom của màn hình: tránh đặt action quan trọng — wrist position
  khó với tới; top: tránh — Digital Crown che.
- Rounded corners: content phải chịu được corner radius — padding đủ.

## 3. Navigation tối giản

- **Vertical page/tab**: page-based (WKInterfaceController pages) hoặc
  tab đơn giản — KHÔNG navigation stack sâu.
- Drill-down tối đa 1–2 level; mọi thứ khác phải ≤2 tap từ watch face.
- Deep link từ complication thẳng vào detail — không qua menu.
- Back = swipe down / crown press — giữ convention.

## 4. Input method

- **Digital Crown** (Apple Watch): scroll chính — đừng bắt user touch
  scroll khi crown available; crown press = home/back.
- Touch: tap target lớn (~≥44pt tương đương — thực tế nên chiếm phần
  lớn width màn hình).
- Dictation/Scribble/QuickType cho text — text input trên watch luôn
  khó, minimize.
- Action button / double-tap gestures nếu device hỗ trợ.

## 5. Complications (watchOS) / Tiles (Wear OS)

- Complication = entry point từ watch face — phải glanceable, tap →
  deep link vào đúng context.
- Families: circular, rectangular, inline, corner — design data cho
  mọi family app support.
- Wear OS tiles: glanceable card, tap → app; tile refresh không
  frequent (battery).

## 6. Health & fitness context

- Đơn vị rõ ràng, animate cho workout live metrics.
- Haptic alerts cho milestone (tránh chỉ visual — user không nhìn màn hình).
- Always-on workout mode: dimmed UI vẫn đọc được số liệu chính.

## 7. Notifications trên watch

- Rút gọn từ phone — short look (tự ẩn) vs long look (detail + action).
- Action buttons: Reply/Mark done — tối đa 2 actions.
- Không notification dài — user chuyển sang phone nếu cần.

## 8. Tránh

- Chart/graph phức tạp — đơn giản hóa thành number + trend arrow.
- Form dài, text field nhiều — dùng dictation hoặc defer sang phone
  (handoff: "Continue on iPhone").
- Nút nhỏ xếp hàng — 1 action chính to rõ.
- Animation dài — watch UI phản hồi nhanh, subtle.
- App chỉ là "phone UI thu nhỏ" — phải thiết kế riêng cho wrist.

## 9. Checklist watch

- [ ] Mỗi screen 1 ý chính, đọc được <2s
- [ ] Crown scroll hoạt động, crown press = back/home
- [ ] Tap target chiếm đa số width, không nút nhỏ xếp hàng
- [ ] Complication/tile: glanceable + deep link đúng context
- [ ] Always-on dimmed state đọc được
- [ ] Haptic cho alert quan trọng (không chỉ visual)
- [ ] Text input qua dictation/Scribble, không keyboard ảo
- [ ] Long look/short look notification đúng spec
- [ ] Round corners + wrist position: action quan trọng không ở mép khó với
