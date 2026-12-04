# Android UI/UX Reference — Material Design 3

> last-verified: 2026-12 (review định kỳ 6 tháng — xem PLAN.md)

> Material Design 3 (Material You). Last verified: 2025.
> Framework: Jetpack Compose (ưu tiên) hoặc Views + Material Components.

## 1. Nguyên tắc nền

- **Dynamic color**: app nên derive color scheme từ wallpaper user
  (Material You) — `dynamicLightColorScheme()`/`dynamicDarkColorScheme()`.
- **Elevation & surface**: surface container roles (surface, surfaceVariant,
  surfaceContainer...) thay vì màu phẳng — tonal elevation.
- **Shape system**: corner radius nhất quán theo component type
  (extraSmall→extraLarge + full).

## 2. Navigation chuẩn

| Pattern | Khi nào | Component |
|---------|---------|-----------|
| Navigation bar (bottom) | 3–5 top-level destination | `NavigationBar` — icon+label, badge được |
| Navigation rail | Tablet/large screen | `NavigationRail` |
| Drawer | Nhiều section phụ, ít dùng | `ModalNavigationDrawer` |
| Tabs | Peer views trong 1 section | `TabRow`/`ScrollableTabRow` |
| Top app bar | Title + actions | `TopAppBar` — scroll behavior collapse |

- **Predictive back gesture** (Android 13+): bật `android:enableOnBackInvokedCallback`
  — user expect back hoạt động mọi nơi.
- Deep link + state restore: nav graph phải survive process death
  (`rememberSaveable`, ViewModel + SavedStateHandle).

## 3. Layout & system bars

- **Edge-to-edge bắt buộc** (Android 15 enforced): `enableEdgeToEdge()`,
  content chạy dưới system bars — dùng `WindowInsets` padding.
- `statusBars`, `navigationBars`, `ime` insets — padding/safe drawing.
- IME: `imePadding()` cho input field, scroll khi keyboard mở.
- Display cutout: `displayCutout` padding.
- Orientation: handle config change đúng (don't restart activity mất state).

## 4. Touch & interaction

- Touch target **≥48×48dp** (Material minimum, khuyến nghị 48dp).
- **Ripple feedback** bắt buộc trên mọi clickable — `rememberRipple()`/
  `LocalIndication`. Không custom touch feedback tự chế.
- State layer: pressed/hover/focus/dragged dùng opacity overlay chuẩn.
- Long-press → contextual menu; swipe refresh `PullToRefreshBox`.
- Không gesture-only action — luôn có visible affordance.

## 5. Typography — Material type scale

- Dùng `MaterialTheme.typography` roles (displayLarge→labelSmall),
  KHÔNG hardcode sp.
- Font: Roboto mặc định, hoặc downloadable font; hỗ trợ font scale
  hệ thống (đừng fix `sp` chống scale — đó là accessibility feature).
- Line height đi kèm size trong type scale; đừng set riêng.

## 6. Color & theming

- `MaterialTheme.colorScheme` semantic roles: primary, onPrimary,
  surface, onSurface, error, outline... — không dùng raw color.
- Dynamic color khi API 31+: fallback seed color cho cũ hơn.
- Dark theme bắt buộc test; `isSystemInDarkTheme()`.
- Contrast: on-color pairs đảm bảo AA (Material roles đã tính sẵn).

## 7. Components chuẩn (ưu tiên dùng, không custom)

- Button: Filled > Tonal > Outlined > Text theo hierarchy.
- FAB: 1 per screen, action chính; extended FAB khi cần label.
- Cards, dialogs (`AlertDialog`), bottom sheets (`ModalBottomSheet`),
  snackbars (transient feedback — không dùng cho error blocking).
- TextField: supporting text, error text, leading/trailing icon.
- Lists: `LazyColumn` + item keys ổn định; dividers theo spec.

## 8. States & feedback

- Loading: `CircularProgressIndicator` cho action, skeleton/shimmer
  cho content load.
- Empty: icon + headline + body + CTA button.
- Error: Snackbar cho transient, full-screen error cho blocking
  (kèm retry).
- Offline: banner trên cùng + retry queue cho action.
- Success: Snackbar ngắn hoặc inline confirmation.

## 9. Permissions & notifications

- Runtime permission: giải thích TRƯỚC khi show system dialog
  (educational UI) — đặc biệt camera/location.
- Notification channel bắt buộc API 26+; user control được.
- Không xin POST_NOTIFICATIONS ngay launch — contextual.

## 10. Cấm / tránh

- Không iOS idiom: không swipe-back giả iOS trên Android, không
  dùng Cupertino-style khi target Android-only.
- Không hardcode `dp` cho text (dùng `sp`), không fix orientation
  trừ khi thật cần (camera/game).
- Không disable font scale, không `isFocusable=false` trên button.
- Không dialog cho mọi thứ — bottom sheet cho secondary action,
  snackbar cho confirmation.
- Không edge-to-edge violation: content bị system bar che = bug.

## 11. Checklist Android

- [ ] Edge-to-edge + WindowInsets đúng (status/nav/IME/cutout)
- [ ] Predictive back hoạt động
- [ ] Touch target ≥48dp, ripple đầy đủ
- [ ] Dynamic color + dark theme OK
- [ ] Font scale 200% không vỡ
- [ ] TalkBack: contentDescription, traversal order, live region
- [ ] Process death: state restore qua ViewModel
- [ ] Permission asks có educational UI trước
- [ ] LazyColumn keys ổn định, không jank
