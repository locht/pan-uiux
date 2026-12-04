# visionOS UI/UX Reference — Spatial Computing

> last-verified: 2026-12 (review định kỳ 6 tháng — xem PLAN.md)

> visionOS không phải "iPadOS to" — là không gian 3D với window nổi,
> depth, eye+hand input. Last verified: visionOS 1/2 era (2025).

## 1. Nguyên tắc spatial

- **Windows nổi trong không gian** — app sống trong môi trường user,
  không chiếm toàn bộ attention như fullscreen mobile.
- **Depth là kênh thông tin**: z-axis layering, parallax, volumetric
  content — dùng có chủ đích, không phải decoration.
- **Shared space vs Full Space**: hầu hết app nên ở shared space
  (cạnh app khác); full space chỉ cho immersive experience
  (game, media, training) — và phải có "environment anchor" rõ.
- **Comfort > density**: vergence-accommodation conflict — tránh text
  nhỏ dense, tránh element quá gần mắt, tránh motion nhanh trong
  peripheral.

## 2. Window & ornaments

- Window: size user resize được, position user đặt — tôn trọng,
  đừng force layout.
- **Ornaments**: thanh tool nhỏ gắn mép window (top/bottom) cho
  action phụ — không nhồi toolbar desktop vào window.
- Multiple windows: app có thể mở nhiều window độc lập — mỗi window
  1 task/context.
- Volume (volumetric): cho 3D object cần depth thật (product view,
  anatomy) — SwiftUI `Volume`/RealityKit.

## 3. Input — eye + hand, không touch
- **Eye tracking = hover/aim**, **pinch = click/drag**.
- Mọi interactive element cần **hover effect rõ** (highlight khi
  nhìn) — không có cursor nhưng có gaze indicator.
- Pinch target: đủ lớn, spacing đủ — aim precision kém mouse.
- Direct gesture (chạm vào object ảo) cho manipulation tự nhiên.
- Voice input (Siri/Dictation) là first-class — thiết kế cho voice.

## 4. Navigation

- App icons trong shared space → tap mở window; home = Digital Crown
  press / pinch up gesture.
- Trong app: tabs/sections trong window, hoặc nhiều window cho
  parallel tasks.
- No hamburger menu kiểu mobile — ornaments + toolbar + keyboard
  (nếu paired) thay thế.

## 5. Immersive experiences (full space)

- `ImmersiveSpace` + RealityKit/ARKit:
  - Bounded (360° video/world) vs Mixed (ảo+thật) vs Progressive
    (mở dần từ window sang immersive).
- Passthrough: giữ passthrough tối đa trừ khi immersive thật cần
  full occlusion — user vẫn cần thấy phòng.
- Environment anchors: đặt content ở chỗ user đứng/ngồi quen.

## 6. Content guidelines

- Text: đủ lớn, đủ contrast với environment (environment-aware
  materials); Dynamic Type support.
- 3D model: LOD hợp lý, không quá nặng — render budget thật.
- Audio spatial: âm thanh định hướng đúng vị trí object ảo.

## 7. Tránh

- 2D app phẳng stretch fullscreen — phí spatial, gây khó chịu.
- Text nhỏ dense kiểu desktop — không đọc được ở khoảng cách arm's
  length trong không gian.
- Element đột ngột xuất hiện trong peripheral vision — fade/scale
  transition nhẹ nhàng.
- Yêu cầu sustained gaze (nhìn chằm chằm) — mỏi mắt; dùng glance.
- Motion nhanh/parallax mạnh — motion sickness trong VR.
- Assume user đứng yên — họ có thể đi lại trong roomscale.

## 8. Comfort checklist

- [ ] Element quan trọng trong comfortable zone (trung tâm, tầm tay)
- [ ] Text ≥ comfortable reading size ở khoảng cách typical
- [ ] Hover state rõ cho mọi interactive element (gaze aim)
- [ ] Pinch target đủ lớn + spacing
- [ ] Transition mềm, không cut đột ngột
- [ ] Không sustained-gaze interaction
- [ ] Immersive chỉ khi cần; passthrough mặc định
- [ ] Window resize/position do user kiểm soát
- [ ] Ornaments cho action phụ thay vì toolbar dày
- [ ] Voice + indirect pinch alternatives cho mọi action chính
