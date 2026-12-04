# Motion / Animation Reference

> last-verified: 2026-12 (review định kỳ 6 tháng — xem PLAN.md)

> Animation phục vụ function: feedback, continuity, hierarchy.
> Animation vì "đẹp" mà không mục đích = cấm. Last verified: 2025.

## 1. Nguyên tắc

- **Motion có nghĩa**: animate để trả lời "cái gì vừa xảy ra / sắp
  xảy ra" — element từ đâu đến, đi đâu, liên quan thế nào.
- **Nhanh hơn bạn nghĩ**: UI animation hiếm khi cần >400ms.
  Micro-interaction: 100–200ms. Transition màn hình: 200–350ms.
- **Transform & opacity only**: animate `transform`/`opacity` —
  GPU-composited, 60fps dễ. Tránh animate width/height/top/left
  (layout thrash).
- **Easing có chủ đích**: ease-out cho enter (nhanh rồi chậm dần —
  tự nhiên), ease-in cho exit, standard curve cho move.
  Spring cho gesture-driven (iOS feel).

## 2. Duration guidelines

| Loại | Duration | Easing |
|------|----------|--------|
| Micro (hover, press, toggle) | 100–150ms | ease-out |
| Feedback (toast, tooltip) | 150–200ms | ease-out / spring |
| Element enter/exit (dropdown, modal) | 200–250ms | ease-out / standard |
| Screen transition | 250–350ms | shared element > fade > slide |
| Page/route change | 200–300ms | platform convention |
| Loading shimmer | 1.5–2s loop | linear (nhưng respect reduced-motion) |

## 3. Shared element & continuity

- Navigation push: content trượt theo hướng (iOS slide, Android shared
  axis) — tạo cảm giác hierarchy.
- Shared element transition (hero image → detail) mạnh nhất cho
  gallery/product — nhưng chỉ khi mapping rõ ràng.
- Không transition "random" — mọi motion phải kể được câu chuyện
  không gian.

## 4. Platform conventions

| Platform | Feel | Lưu ý |
|----------|------|-------|
| iOS | Spring physics, subtle bounce | `spring(response:dampingFraction:)` |
| Android | Emphasized/decelerate curves M3 | `FastOutSlowIn`, shared axis X/Y/Z |
| Web | CSS transitions/keyframes | `cubic-bezier` standard; View Transitions API |
| Desktop | Gần như không animation | Instant response > animation |
| Watch/TV | Tối giản, instant | Glanceable — animation = distraction |
| visionOS | Smooth spatial, depth-aware | Tránh vestibular triggers |

## 5. Accessibility — BẮT BUỘC

- `prefers-reduced-motion: reduce` (web/CSS): tắt/paraphrase
  animation — giữ fade ngắn nếu cần thiết.
- iOS: `accessibilityReduceMotion` environment — thay slide bằng
  crossfade.
- Android: `animatorDurationScale` + `ValueAnimator.areAnimatorsEnabled()`.
- vestibular disorders: tránh parallax, zoom, spin, large translation.
- Auto-playing animation/video: pause control bắt buộc.

## 6. Loading & progress

- Determinate progress khi biết %; indeterminate khi không.
- Skeleton shimmer > spinner cho layout đã biết shape.
- Optimistic UI cho action nhanh (like, toggle) — revert nếu fail.
- Không animation giả (fake progress bar chạy vòng) — user phát hiện.

## 7. Gesture animation

- Gesture-driven phải **1:1 tracking** (drag theo ngón tay) rồi
  spring về vị trí hợp lệ khi release — không animate trước rồi mới follow.
- Velocity quan trọng: flick nhanh → dismiss kể cả distance ngắn.
- Haptic đánh dấu threshold (snap point, dismiss commit).

## 8. Cấm

- Animation trang trí không liên quan action (floating blobs,
  auto-rotating gradient) trên UI tool/productivity.
- Loop animation vô hạn trên element không phải loading.
- `transition: all` — liệt kê property cụ thể.
- Animation block interaction (user phải chờ animation xong mới click).
- Stagger delay quá dài (>100ms/item trên list dài).
- Zoom/scale trên text body — gây khó đọc + motion sickness.

## 9. Checklist motion

- [ ] Mọi animation có mục đích (feedback/continuity/hierarchy)
- [ ] Duration trong range guidelines
- [ ] Chỉ animate transform/opacity (trừ layout animation có chủ đích)
- [ ] `prefers-reduced-motion` / platform equivalent được tôn trọng
- [ ] Không animation block input
- [ ] Gesture 1:1 tracking + spring settle
- [ ] Exit nhanh hơn enter (hoặc bằng)
- [ ] Loading state dùng đúng loại (skeleton/spinner/progress)
