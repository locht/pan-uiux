# Framework Cheat Sheet — "X làm Y bằng gì"

> last-verified: 2026-12 (review định kỳ 6 tháng — xem PLAN.md)

> Bảng tra nhanh convention theo framework. Khi platform-detect xác định
> framework, đọc bảng này trước khi viết code — dùng đúng idiom của
> framework, đừng fight nó. Last verified: 2025.

## Web — React / Next.js

| Việc | Cách chuẩn |
|------|-----------|
| Component | Function component + hooks; KHÔNG class component trong code mới |
| State | `useState` local → `useContext`/Zustand/Redux khi share; server state → React Query/SWR |
| Side effect | `useEffect` + cleanup; data fetch trong Server Component (Next) hoặc route loader |
| Form | React Hook Form + Zod; hoặc `<form action>` server action (Next) |
| Style | Tailwind utilities / CSS modules / styled theo DS repo — chọn 1 |
| List lớn | Virtualize (TanStack Virtual) >50 items |
| i18n | next-intl / react-i18next — string trong `messages/*.json` |
| Image | `next/image` (Next) — tự optimize + lazy + sizes |
| Font | `next/font` — tự host + subset + `font-display: swap` |

## Web — Vue / Nuxt

| Việc | Cách chuẩn |
|------|-----------|
| Component | `<script setup>` SFC; Composition API (không Options API mới) |
| State | `ref`/`reactive` → Pinia store khi share |
| Data fetch | `useFetch`/`useAsyncData` (Nuxt) — đừng fetch trong `onMounted` nếu SSR được |
| Form | VeeValidate + Zod/Yup |
| i18n | `@nuxtjs/i18n` + `useI18n()` |

## Web — Svelte / SvelteKit

| Việc | Cách chuẩn |
|------|-----------|
| Component | `.svelte` SFC — reactive bằng `$:` và `$state` (Svelte 5 runes) |
| State | `$state`/`$derived` local → context/store khi share |
| Data fetch | `load` function trong `+page.js/+layout.js` (SSR) |
| Form | superforms hoặc native + action |

## Web — Angular

| Việc | Cách chuẩn |
|------|-----------|
| Component | Standalone components + signals (`signal()`, `computed()`, `effect()`) |
| State | Services + signals; NgRx chỉ khi thật cần |
| Data fetch | HttpClient trong service + `async` pipe / signal |
| Form | Reactive Forms + validators |
| i18n | `$localize` / Transloco / ngx-translate |

## iOS — SwiftUI (ưu tiên) / UIKit

| Việc | Cách chuẩn |
|------|-----------|
| UI | Declarative `View` struct + `body`; state qua `@State`/`@Binding`/`@ObservedObject`/`@StateObject`/`@Environment` |
| Navigation | `NavigationStack(path:)` + `navigationDestination`; `TabView` ≤5 tabs |
| Data | `@Observable` model (iOS 17+) hoặc ObservableObject; async/await + `.task` |
| List | `List` + `ForEach` + `.refreshable`; `LazyVStack` cho list dài |
| String | `LocalizedStringKey` / `String(localized:)` + String Catalog (.xcstrings) |
| UIKit fallback | Chỉ khi cần UIViewRepresentable cho control chưa có SwiftUI |

## Android — Compose (ưu tiên) / Views

| Việc | Cách chuẩn |
|------|-----------|
| UI | `@Composable` + `Modifier` chain; state hoisting: stateless component + state ở caller/VM |
| State | `remember`/`rememberSaveable` local → `ViewModel` (`viewModel()` + `StateFlow`/`collectAsState`) khi share |
| Side effect | `LaunchedEffect`/`DisposableEffect`; không side-effect trong composition |
| Navigation | Navigation Compose (`NavHost` + routes) |
| List | `LazyColumn`/`LazyRow` + `key` ổn định + `contentType` |
| String | `stringResource(R.string.x)` + strings.xml per-locale |
| Theme | `MaterialTheme.colorScheme/typography` — không raw color |

## Flutter

| Việc | Cách chuẩn |
|------|-----------|
| UI | Widget tree immutable + `setState`/`ValueNotifier`/Riverpod/Bloc cho state |
| State | Riverpod/Bloc/Cubit khi share — `setState` chỉ local đơn giản |
| Navigation | `Navigator` + named routes / go_router |
| List | `ListView.builder` (lazy) — KHÔNG `Column` của children cho list dài |
| String | `AppLocalizations` (flutter gen-l10n) + `.arb` files |
| Theme | `ThemeData` + `ColorScheme`/`TextTheme` |

## React Native / Expo

| Việc | Cách chuẩn |
|------|-----------|
| Component | Function component + hooks (như React) |
| Platform split | `.ios.tsx`/`.android.tsx`/`.native.tsx`/`.web.tsx` file suffix |
| Navigation | React Navigation (native-stack, bottom-tabs, drawer) |
| List | `FlatList`/`SectionList` + `keyExtractor` — KHÔNG `.map` list dài |
| State | Zustand/Jotai/Context; server state → TanStack Query |
| String | i18next + `app.json` expo-localization |
| Storage | AsyncStorage (nhỏ) / expo-sqlite / MMKV (nhanh) |

## Desktop — Electron / Tauri

| Việc | Cách chuẩn |
|------|-----------|
| Process | main (Node/Rust, privileged) ↔ renderer (web UI) — giao tiếp qua IPC, KHÔNG expose node trực tiếp |
| Menu | Native menu (`Menu.setApplicationMenu`) hoặc in-app khi frameless |
| Window | `BrowserWindow`/`WebviewWindow` — state persist, min size |
| Auto-update | electron-updater / Tauri updater plugin |
| Security | contextIsolation ON, nodeIntegration OFF, CSP — xem pan-security |

## Desktop native — WinUI/WPF, AppKit/SwiftUI, Qt/GTK

| Việc | Cách chuẩn |
|------|-----------|
| WinUI/WPF | MVVM (CommunityToolkit.Mvvm), XAML + data binding, commands |
| macOS | SwiftUI declarative + `@State`/`@ObservedObject`; menu qua `commands`/`CommandGroup` |
| Qt | signals/slots + QML hoặc widgets; Q_PROPERTY cho binding |
| GTK/libadwaita | `AdwApplication` + `AdwPreferencesWindow` cho settings; blueprint UI |

## Nguyên tắc chung mọi framework

1. **Đọc docs/convention của framework trước** — mỗi framework có "cách
   làm đúng" riêng; code chạy được ≠ code idiomatic.
2. **Đừng fight the framework** — không disable tính năng cốt lõi
   (RN bridge, Flutter rebuild, Compose recomposition) để "tiện".
3. **State ở đúng tầng** — local vs shared vs server phân rõ;
   prop drilling >10 tầng = cần state management.
4. **Convention file naming** của repo thắng convention chung —
   nhìn file xung quanh trước khi đặt tên.
