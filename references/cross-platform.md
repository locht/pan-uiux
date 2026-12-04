# Cross-Platform UI Reference — RN / Expo / Flutter / KMP / Capacitor

> last-verified: 2026-12 (review định kỳ 6 tháng — xem PLAN.md)

> App chạy nhiều OS: KHÔNG được chọn 1 design language duy nhất áp cho tất
> cả — phải **adaptive theo platform**. Last verified: 2025.

## 1. Nguyên tắc adaptive

```
Cùng 1 app, khác "idiom" theo OS:
- iOS  → Apple HIG feel (swipe-back, SF-style icons, grouped lists)
- Android → Material feel (ripple, FAB, bottom nav, elevation)
- Web/Desktop (nếu có) → web/desktop convention
```

Brand (màu, font, logo) thống nhất — **interaction idiom theo platform**.
User mỗi OS đều "quen tay" — đừng bắt họ học lại.

## 2. React Native / Expo

| Nhu cầu | Cách làm |
|---------|----------|
| Component khác nhau theo OS | File suffix `.ios.tsx` / `.android.tsx` / `.native.tsx` / `.web.tsx` — bundler tự chọn |
| Style khác nhau | `Platform.select({ ios: {}, android: {} })` hoặc `Platform.OS === 'ios'` |
| Navigation | `@react-navigation` — bottom tabs (iOS: icons, Android: labels+icons), native-stack |
| Icons | `@expo/vector-icons` (Ionicons/F Miller) hoặc react-native-vector-icons; SF Symbols qua `expo-symbols` |
| Touch target | `hitSlop` + minHeight 44 (iOS) / 48 (Android) — dùng `Platform.select` |
| Haptic | `expo-haptics` — impact/notification feedback theo action |
| Safe area | `react-native-safe-area-context` — `useSafeAreaInsets` cho notch/home indicator |
| Font | Custom font load qua `expo-font` / `@expo-google-fonts` — đừng giả system font |

**CẤM:** dùng `Alert.alert` cho mọi confirm (Android expect Material dialog);
dùng modal full-screen cho action nhỏ; hardcode status bar height.

## 3. Flutter

| Nhu cầu | Cách làm |
|---------|----------|
| Theme theo platform | `ThemeData(platform: ...)` hoặc `ThemeData.light()/dark()` + `platform` checks; Cupertino theme cho iOS feel |
| Widget adaptive | `Adaptive` widgets không có sẵn — tự wrap: `Platform.isIOS ? CupertinoX : MaterialY` |
| Navigation | `Navigator` + `CupertinoPageRoute` (iOS feel) / `MaterialPageRoute` (Android feel) |
| Icons | `CupertinoIcons` vs `Icons` (Material) — chọn theo `Theme.of(context).platform` |
| Chuẩn hay gặp | Dùng `flutter_adaptive_scaffold` / `adaptive_dialog` packages |

## 4. Kotlin Multiplatform / Compose Multiplatform

- `expect`/`actual`: khai báo UI contract chung, implement riêng iOS
  (Compose Multiplatform → UIKit interop) và Android (Compose).
- Design tokens share qua `commonMain`; platform theme qua `actual`.
- Navigation: Compose Navigation multiplatform hoặc Decompose/Kodein.

## 5. Capacitor / Ionic (web wrap mobile)

- Web UI + Capacitor bridge → app iOS/Android.
- **Phải** thêm mobile affordances: touch targets ≥44/48px, safe-area
  (`viewport-fit=cover` + `--safe-area-inset-*`), không hover-only,
  bottom nav thay sidebar trên mobile width.
- Ionic components có `mode="ios"|"md"` tự adaptive — dùng nó thay vì
  custom.

## 6. Khi nào KHÔNG cần adaptive

- Design system riêng của brand áp cho mọi platform (ví dụ app nội bộ
  doanh nghiệp với DS thống nhất) — vẫn phải tôn trọng *layout
  convention* và *input method* của platform, chỉ visual có thể chung.
- Game (xem pan-gaming), kiosk, hay single-platform build.

## 7. Checklist cross-platform

- [ ] Mỗi OS target có idiom đúng (HIG feel iOS / Material feel Android)
- [ ] File suffix / Platform.select dùng đúng chỗ, không `if (iOS)` rải rác
- [ ] Safe area + system bars xử lý trên mọi OS
- [ ] Touch target đúng per-OS minimum
- [ ] Icon set nhất quán trong 1 platform (không trộn SF + Material lung tung)
- [ ] Navigation pattern phù hợp form factor (phone vs tablet vs desktop-web)
- [ ] Test trên cả 2 OS — không chỉ OS dev đang dùng
