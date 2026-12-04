# Devices & Form Factors — pan-uiux

> last-verified: 2026-12 (review định kỳ 6 tháng — xem PLAN.md)

> Form factor "đặc biệt" ngoài phone/tablet/desktop/watch/TV/visionOS.
> Mỗi cái có ràng buộc riêng — đừng apply convention phone lên.

## Automotive — Android Automotive OS / CarPlay / Android for Cars

**Driver distraction rules là pháp lý, không phải gợi ý.**

- Driver-mode UI: tối đa ~6 phần tử nhìn cùng lúc, touch target lớn,
  text to — driver chỉ liếc 1–2 giây.
- Template-based: Android Automotive bắt buộc dùng app templates
  (Navigation/Point of Interest/Climate...) — KHÔNG custom layout tự do
  khi chạy trên head unit.
- Voice-first: mọi action phải có voice equivalent ("OK Google"/Siri).
- CarPlay: tuân thủ Apple CarPlay HIG — list-based, không video nặng.
- Parked vs driving state: nhiều app giới hạn feature khi đang lái —
  detect driving state qua CarPlay/Android Auto API, KHÔNG đoán.
- Test trên emulator + head unit thật; contrast dưới nắng gắt rất khác.

## Handheld PC — Steam Deck / ROG Ally / Legion Go

- Hybrid: handheld (màn 7", gamepad) ↔ docked (TV/monitor) — UI scale
  giữa 2 mode; gamepad UI bắt buộc (Xbox-style prompts).
- Linux (Deck): Proton quirks, verify trên Linux nếu ship PC.
- Màn nhỏ + ngồi gần: desktop density OK nhưng font đừng quá nhỏ.

## Smart display — Nest Hub / Echo Show / smart clock

- Ambient + glanceable: UI ở chế độ screensaver/demo phần lớn thời gian —
  thiết kế " đẹp khi idle".
- Camera/sensor context: ambient mode đổi theo phòng/người.
- Voice-first interaction; touch secondary.
- Không notification spam — ambient display không phải điện thoại.

## E-ink / Kindle / e-reader

- Không animation, không video, không màu đa sắc (grayscale).
- Refresh chậm (~100–300ms): mọi "animation" phải là page-turn model.
- Contrast ngược (nền sáng chữ tối) là chuẩn — dark mode = inversion,
  phải test riêng.
- Font: serif đọc lâu tốt hơn; kích thước text user-adjustable.

## Kiosk / POS / Self-service

- Touch-only, không keyboard/mouse — mọi flow phải hoàn tất bằng touch.
- Idle attract loop: quay về home sau timeout; session timeout rõ ràng.
- Accessibility vẫn bắt buộc (WCAG) dù là kiosk — staff+public dùng chung.
- Payment/confirmation flows: confirm screen rõ, chống double-tap.
- Tethered hardware (printer, scanner, card reader): error states cho
  từng device ngoại vi.

## VR standalone (Quest...) — ngoài visionOS

- Comfort rules giống visionOS (xem `visionos.md`): frame rate ổn định,
  không motion nặng, comfortable zones.
- Hand tracking + controllers fallback — không giả định 1 input.
- Passthrough mặc định; full immersive chỉ khi cần.

## Foldable (đã cover trong tablet.md — nhắc lại)

- Hinge-aware: tránh content dưới crease; posture (laptop/tabletop/
  book) thay đổi layout — test Flex mode.

## Nguyên tắc chung cho form factor đặc biệt

1. **Detect capability runtime** — đừng hardcode "máy này màn hình bao
   nhiêu inch"; dùng size class/window metrics thật.
2. **Input fallback đầy đủ** — thiếu 1 loại input ≠ không dùng được
   (xem thêm pan-gaming devices.md cho game).
3. **Môi trường thật khắc nghiệt hơn** — nắng (car), ồn (kiosk), tay
   bận (handheld), pin yếu (e-ink) — test điều kiện thật.
4. **Platform có guideline RIÊNG** — automotive có template bắt buộc,
   CarPlay có HIG riêng, visionOS có spatial rules — đọc docs platform
   trước khi design, đừng suy diễn từ phone.
