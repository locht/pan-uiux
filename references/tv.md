# TV UI/UX Reference — Android TV / tvOS / Android TV

> last-verified: 2026-12 (review định kỳ 6 tháng — xem PLAN.md)

> "10-foot UI": user xem từ ~3m, điều khiển bằng remote D-pad.
> Last verified: 2025.

## 1. Nguyên tắc 10-foot

- **Focus là everything**: TV không có cursor — D-pad di chuyển
  focus highlight rõ ràng giữa các element. Focus state phải
  unmistakable (scale + border + color).
- **Overscan**: TV cũ crop ~5% mép — content quan trọng cách viền
  ≥48dp safe margin (hoặc dùng `android:fitsSystemWindows` + overscan API).
- **Đọc từ xa**: font lớn (tối thiểu ~16sp effective, title 20sp+),
  contrast cao, không text nhỏ.
- **Một tay cầm remote**: tối đa ~6–8 bước D-pad từ home đến content
  bất kỳ; breadcrumbs/back stack rõ.

## 2. Navigation

- **Rows (Leanback)**: horizontal rows của card — pattern chính
  Android TV (`androidx.leanback` BrowseSupportFragment / Compose
  `TvLazyRow`).
- **Top tabs**: category tabs ngang phía trên.
- **Sidebar** (tvOS-style / Android TV newer): left nav cho settings/
  sections — ít dùng hơn rows.
- **Back stack**: remote Back + D-pad Down ở top = về; giữ consistent.
- **Channel/banner hero**: app có thể có hero banner auto-focus đầu tiên.

## 3. Focus & input

- D-pad Up/Down/Left/Right deterministic — không focus "rơi" khó đoán.
- Focus animation: scale 1.0→1.05–1.1 + elevation — nhanh (~150ms).
- **Long-press OK** = context menu; OK = select; Back = up.
- Voice search remote (Android TV) — search phải có voice entry rõ.
- Gamepad support nếu app là game/media — D-pad + A/B/X/Y mapping chuẩn.

## 4. Content display

- Poster art 16:9 hoặc 2:3 (movie poster) — resolution cao, không
  upscale mờ.
- Metadata dưới poster: title, year, rating — ngắn gọn, readable.
- Progress bar cho video continue-watching — luôn thấy.
- Auto-play preview trailer khi focus (nếu app media) — cân nhắc
  bandwidth + user setting.

## 5. Settings & forms trên TV

- Settings dạng list focus-based, KHÔNG phải form web.
- Text input: on-screen keyboard D-pad (chậm!) — ưu tiên voice
  search, recent items, autocomplete gợi ý.
- Pin code / login: ưu tiên device-link (QR trên phone → approve trên TV)
  hoặc simple remote-friendly input.

## 6. Performance trên TV hardware yếu

- TV box yếu hơn phone — decode video hardware, không software.
- Bitmap cache cho poster row — scroll mượt.
- Cold start <5s target; splash nhẹ.

## 7. Tránh

- Hover-only info — focus phải reveal mọi info cần thiết.
- Element quá nhỏ cho D-pad aim — spacing đủ giữa focus targets.
- Text input dài trên TV — defer sang phone app.
- Animation liên tục — TV 60Hz budget + user xem lâu.
- Assume touchscreen — TV không có.
- Nhiều overlay dialog chồng — TV dialog đơn giản, 1 lớp.

## 8. Checklist TV

- [ ] Mọi element reachable + focusable bằng D-pad
- [ ] Focus highlight unmistakable mọi state
- [ ] Safe margin overscan ≥48dp
- [ ] Font đủ lớn đọc từ 3m
- [ ] Back stack consistent, ≤8 steps tới mọi content
- [ ] Remote Back hoạt động mọi màn
- [ ] Voice search entry rõ ràng
- [ ] Text input tránh/giảm tối đa, có alternative
- [ ] Poster/content resolution cao, không mờ
- [ ] Cold start nhanh trên hardware yếu
