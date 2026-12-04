# iOS / iPadOS UI/UX Reference — Apple HIG

> last-verified: 2026-12 (review định kỳ 6 tháng — xem PLAN.md)

> Human Interface Guidelines (HIG). Last verified: iOS 18/iPadOS 18 era.
> Framework: SwiftUI (ưu tiên) hoặc UIKit.

## 1. Nguyên tắc nền

- **Clarity**: text legible mọi size, icon precise, adornment không lấn chức năng.
- **Deference**: UI giúp user hiểu nội dung — không compete với content.
- **Depth**: layering (blur, vibrancy, parallax) thể hiện hierarchy.
- **Consistency**: dùng system component — user đã quen, không phải học lại.

## 2. Navigation chuẩn

| Pattern | Khi nào | Component |
|---------|---------|-----------|
| Tab bar | 2–5 section top-level, peer nhau | `TabView` — KHÔNG quá 5 tabs, tab quan trọng nhất ngoài cùng |
| Navigation stack | Hierarchy drill-down | `NavigationStack` + back button tự động |
| Sheet/modal | Task độc lập, cần focus | `.sheet` — có grabber, swipe-to-dismiss |
| Full-screen cover | Immersive flow (onboarding, camera) | `.fullScreenCover` |
| Split view (iPad) | Master-detail | `NavigationSplitView` |

- **Swipe-back gesture** luôn hoạt động trên navigation stack — đừng phá.
- Modal PHẢI có đường thoát rõ (Cancel/X) trừ khi bắt buộc hoàn thành.

## 3. Layout & safe area

- Safe area bắt buộc: notch, Dynamic Island, home indicator.
  SwiftUI lo phần lớn — đừng hardcode padding top/bottom.
- `ignoresSafeArea` chỉ cho background/media full-bleed.
- iPad regular width: sidebar + content; compact: giống iPhone.
- Support mọi size class; không layout cứng theo 1 device.

## 4. Touch & interaction

- Touch target **≥44×44pt** (HIG minimum).
- Haptic feedback (`UIImpactFeedbackGenerator`/sensory feedback SwiftUI)
  cho action quan trọng — đừng spam.
- Context menu: long-press preview + actions (peek & pop pattern).
- Drag & drop, swipe actions trên list (`swipeActions`) — tận dụng
  gesture chuẩn thay vì nút nhỏ.
- Không hover-dependent UI; không right-click-only action.

## 5. Typography — Dynamic Type bắt buộc

- Dùng text styles (`.title`, `.body`, `.caption`...) KHÔNG hardcode size.
- Truncation: `.lineLimit` + truncation mode; đừng cắt giữa chừng nếu tránh được.
- SF Symbols cho icon — scale theo Dynamic Type, có `symbolRenderingMode`.
- Minimum readable: body 17pt default; respect Bold Text accessibility.

## 6. Color & materials

- Semantic colors (`Color.primary`, `.secondary`, systemBlue...) tự adapt
  light/dark + Increase Contrast.
- Materials (`.regularMaterial`, `.ultraThinMaterial`) cho blur/vibrancy
  trên content — đừng dùng alpha đen/trắng tự chế.
- Accent color 1 màu brand cho interactive elements; destructive = red.
- Dark mode test bắt buộc — semantic color lo 90%.

## 7. iPad specifics

- Pointer support (trackpad/mouse): hover effects, right-click context
  menu, keyboard shortcuts (`⌘`) — app iPad phải dùng được không touch.
- Drag & drop giữa các vùng; multi-window (`WindowGroup`) nếu phù hợp.
- Sidebar collapse modes; toolbar adaptive.

## 8. States & feedback

- Loading: `.refreshable` pull-to-refresh, skeleton hoặc ProgressView.
- Empty state: SF Symbol lớn + title + subtitle + CTA.
- Error: alert cho blocking, inline banner cho non-blocking.
- Haptic + animation ngắn (spring) cho confirm actions.

## 9. Cấm / tránh

- Không custom navigation bar giả system nav bar.
- Không button style lẫn lộn trong cùng 1 screen (bordered + plain +
  filled tùy tiện).
- Không parallax/animation liên tục gây motion sickness.
- Không xin permission ngay mở app — contextual ask khi user hiểu giá trị.
- Không notification permission ask lúc launch.

## 10. Checklist iOS

- [ ] Tab ≤5, nav stack swipe-back hoạt động
- [ ] Safe area / Dynamic Island / home indicator OK trên mọi device
- [ ] Dynamic Type: text scale 200% không vỡ layout
- [ ] Dark mode + Increase Contrast OK
- [ ] VoiceOver: mọi element có label, order hợp lý
- [ ] Touch target ≥44pt
- [ ] Reduce Motion được tôn trọng
- [ ] Permission asks contextual, có giải thích trước
