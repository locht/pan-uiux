# PAN-UIUX — Kế hoạch tổng thể

> **Mục tiêu:** Xây dựng bộ rule/checklist UI/UX cài vào các công cụ AI
> lập trình (PAN, Claude Code, Codex) để
> **LLM tự biết phải làm gì** khi code frontend — trên mọi platform:
> web, mobile, desktop, tablet, watch, visionOS, TV...
>
> **Phương pháp:** giống pan-security — "hiến pháp" (AGENTS.md) + rules +
> reference theo platform + script deterministic. Khác biệt cốt lõi:
> thay vì "kẻ tấn công sẽ phá thế nào" → ta hỏi **"user của platform này
> kỳ vọng trải nghiệm gì, và design language nào là chuẩn?"**
>
> **Tham khảo kiến trúc:** [locht/vn-law-check](https://github.com/locht/vn-law-check)
> và [pan-security](../pan-security) — plugin = file markdown + bash script,
> không gửi gì đi đâu; phần deterministic do script làm.

---

## Phần 1 — Bản đồ platform: bài toán cốt lõi

### 1.1 Vì sao cần "platform-first"

Lỗi phổ biến nhất của AI coding agent khi làm UI:

- Viết UI kiểu web (hover, cursor pointer, density cao) cho mobile.
- Dùng Material Design cho app iOS-native (hoặc ngược lại).
- Quên safe-area, notch, Dynamic Island, status bar trên mobile.
- Touch target 24px trên mobile (chuẩn web) thay vì 44pt/48dp.
- Desktop app dùng navigation kiểu mobile (hamburger, bottom tab).
- Watch app nhồi quá nhiều text — glanceable UI đòi hỏi ≤ 3 yếu tố.
- VisionOS dùng window 2D phẳng thay vì spatial window + ornaments.
- Hardcode màu hex khắp nơi → không dark mode, không theme.
- Không có loading/empty/error state → app "chết" khi API lỗi.
- Text hardcode → không dịch được, vỡ layout với tiếng Đức/Pháp/RTL.

→ Mỗi platform có **design language chuẩn** mà user đã quen. pan-uiux
buộc agent detect platform → chọn đúng chuẩn → enforce.

### 1.2 Bản đồ platform → design language

| Platform | Design language chuẩn | Detect bằng | Reference |
|----------|----------------------|-------------|-----------|
| **Web responsive** | Không có "chuẩn duy nhất" — chọn theo framework: Tailwind/shadcn (custom), Material Web, Fluent UI, Carbon, Ant Design... | `package.json` + `index.html`/`next`/`vite`/`nuxt`; không có native project | `web.md` |
| **iOS / iPadOS** | **Apple HIG** — SwiftUI/UIKit; navigation stack/tab bar, gesture, SF Symbols, Dynamic Type | `*.xcodeproj`, `Podfile`, `Info.plist`, `ios/` trong RN/Flutter, Swift/SwiftUI files | `ios.md`, `tablet.md` |
| **Android / Android tablet** | **Material Design 3** — Compose/Views; navigation bar, FAB, Material You dynamic color | `build.gradle`(`com.android`), `AndroidManifest.xml`, `android/` dir | `android.md`, `tablet.md` |
| **Desktop Windows** | **Fluent Design** — WinUI 3 / WPF / Electron | `electron`, `tauri.conf`, `.sln`, `Package.appxmanifest` | `desktop.md` |
| **Desktop macOS** | **Apple HIG (macOS)** — SwiftUI/AppKit; menu bar, toolbar, window chrome | `.xcodeproj` macOS target, `Package.swift`, Electron mac | `desktop.md`, `ios.md` |
| **Desktop Linux** | **libadwaita / KDE HIG / Qt** — platform-native look | `Cargo.toml`+gtk, `CMakeLists`+qt | `desktop.md` |
| **Flutter / React Native / KMP** | Cross-platform → **quyết định theo 2 OS đích**; ưu tiên adaptive theo platform | `pubspec.yaml`, `app.json` expo, `react-native` trong package.json | `platform-matrix.md` |
| **watchOS** | **watchOS HIG** — glanceable, complication, digital crown | watch target trong Xcode, `WKInterface`, Wear OS `build.gradle`+`wear` | `watch.md` |
| **visionOS** | **visionOS spatial design** — window, ornament, volumetric, eye/hand input | `*.xcodeproj` visionOS target, `RealityKit`, `ImmersiveSpace` | `visionos.md` |
| **TV (Android TV / tvOS)** | **10-foot UI** — D-pad focus, overscan, large type | `LEANBACK_LAUNCHER`, `TVInputService`, tvOS target | `tv.md` |
| **Web app đóng gói desktop (Electron/Tauri)** | Web UI + desktop chrome rules (menu bar, shortcuts, window state) | `electron`/`tauri` trong deps | `desktop.md` + `web.md` |

### 1.3 Nguyên tắc chọn style (decision tree)

```
1. Detect platform (script platform-detect.sh — không đoán)
2. Platform native? → dùng design language chuẩn của platform đó
3. Cross-platform framework? → chọn theo OS đích chiếm đa số;
   hoặc "adaptive": render Material trên Android, HIG-style trên iOS
4. Web? → hỏi/đoán design system hiện có trong repo (Tailwind config,
   theme provider, component lib) — KHÔNG tự ý đổi design system
5. Không rõ platform? → hỏi user, KHÔNG mặc định "làm kiểu web"
```

### 1.4 Các "mặt trận" chất lượng UI/UX (song song 19 mặt trận của pan-security)

| # | Mặt trận | Lỗi điển hình | Phòng thủ |
|---|----------|---------------|-----------|
| 1 | **Platform mismatch** | UI sai design language | platform-detect + platform-matrix + rules U01/U02 |
| 2 | **Accessibility** | Thiếu alt/label, contrast thấp, touch target nhỏ | a11y-audit.sh + a11y-checklist.md + rule U04 |
| 3 | **Hardcode & tokens** | Màu hex rải rác, magic px, không dark mode | ui-lint.sh + design-tokens.md + rule U05 |
| 4 | **Responsive/adaptive** | Vỡ layout mobile/desktop, quên breakpoint | web.md + rule U07 |
| 5 | **State coverage** | Chỉ có happy path, không loading/error/empty | ux-patterns.md + rule U06 |
| 6 | **Motion abuse** | Animation thừa, không reduced-motion | motion.md + rule U08 |
| 7 | **i18n/text** | Hardcode text, giả định text ngắn, không RTL | ux-patterns.md + rule U09 |
| 8 | **Performance-as-UX** | Ảnh nặng, list không virtualize, jank | AGENTS.md #10 + web.md |
| 9 | **Platform chrome** | Quên safe-area, status bar, window controls, notch | ios.md/android.md/watch.md |
| 10 | **Navigation idiom** | Hamburger trên desktop, tab bar trên web admin | ux-patterns.md + platform refs |

⭐⭐⭐ = ưu tiên cao nhất cho v0.1: platform-detect, a11y, tokens, states.

---

## Phần 2 — Kiến trúc detection

### 2.1 Ba tầng

```
Tầng 1 — Script deterministic (platform-detect.sh)
   grep tên file đặc trưng: *.xcodeproj, build.gradle, pubspec.yaml,
   electron in package.json, Info.plist, AndroidManifest.xml...
   Output: platform + design language đề xuất + file reference cần đọc.

Tầng 2 — Rules trong AGENTS.md/RULES.md
   Agent tuân thủ sau khi biết platform — không cần LLM "đoán".

Tầng 3 — LLM judgment
   Trường hợp cross-platform/ambiguous: đọc cấu trúc project, hỏi user,
   đề xuất adaptive strategy.
```

### 2.2 Vì sao platform-detect phải là script

Giống pan-security: nhận diện platform bằng pattern file là việc
deterministic — script nhanh, chính xác, không tốn token, không bị
prompt injection lái. LLM chỉ đọc kết quả + phán đoán phần mơ hồ.

### 2.3 a11y-audit và ui-lint — giới hạn thành thật

Script chỉ bắt được **heuristic** (img thiếu alt, màu hex hardcode, px
cố định, `!important`, thiếu aria-label...). Contrast ratio thật, focus
order, screen-reader flow phải review thủ công hoặc tool chuyên
(axe, Lighthouse, Accessibility Inspector). Report phải ghi rõ giới hạn.

---

## Phần 3 — Lộ trình

### Phase 0+1 (v0.2.0 — hiện tại)
- [x] AGENTS.md 10 nguyên tắc, SKILL.md, rules/RULES.md (U01–U10)
- [x] references/: platform-matrix + 9 platform refs + a11y + tokens +
      ux-patterns + motion + anti-patterns
- [x] scripts/: platform-detect (native + multi-platform + KMP),
      a11y-audit (web + Swift/Kotlin/Dart), ui-lint, repo-scan — có --no-fail
- [x] tools/: sync.sh, install.sh, git-hooks/pre-commit, hook-ui-check.sh
      (PreToolUse), adapters/ (claude-code/codex/pan)
- [x] .github/workflows CI + tests/ (51 tests) + examples/
- [x] exit code chuẩn: platform-detect exit 2 khi unknown (không đoán mò)

### Phase 2 (v0.3.0 — xong)
- [x] `ux-reviewer` skill chuyên review (skills/ux-reviewer/SKILL.md —
      input code/screenshot/flow → chấm 7 lớp → report)
- [x] `design-token-generator`: `token-gen.sh <hex>` → CSS vars +
      Tailwind config + Compose colors + iOS assets (light+dark, python3)
- [x] `platform-migrate` checklist: `references/migration.md` —
      web→mobile, iOS↔Android, mobile→desktop, phone→tablet/watch/TV
- [x] `a11y-deep`: `a11y-deep.sh` — axe/pa11y/lighthouse nếu có sẵn
- [x] `pan-uiux.sh` dispatcher entry-point (giống pan-security.sh)
- [x] `references/devices.md` + `frameworks.md` (port từ pan-gaming devices/engines)
- [x] LICENSE MIT

### Phase 3
- [x] PreToolUse hook chặn file UI có BLOCK (hook-ui-check.sh + adapters/claude-code)
- [x] CI template project đích: `examples/github-action-uiux.yml`
- [ ] repo-scan định kỳ CI trên project đích (schedule + alert)

### Phase 4
- [ ] **Perf: scanner single-pass** — a11y-audit/ui-lint spawn grep/sed
      per line → repo lớn (pan-portal ~400 files) mất >8 phút trên SSD
      ngoài. Cần rewrite inner loop thành awk 1-pass hoặc parallel
      per-file (xargs -P). Phát hiện khi test thật 12/2026.
- [~] Visual regression (screenshot diff): `tools/visual-diff.sh` — wrapper
      playwright + ImageMagick nếu đã cài; recommend @playwright/test
      toHaveScreenshot cho CI thật. Full framework cần tooling ngoài repo.
- [x] Red-team: `tests/fixtures/redteam/` — traps.html (aria-hidden focusable,
      icon-only link, marquee không pause) + i18n.jsx (hardcoded strings);
      a11y-audit + ui-lint bắt được tất cả. Giới hạn: keyboard trap modal,
      focus order động, contrast thực tế không detect tĩnh được — cần
      browser tooling (a11y-deep).

---

## Phần 4 — Nguyên tắc maintain

- File này + AGENTS.md + rules/ + references/ là **source of truth**.
  Bản copy sync ra tool khác KHÔNG sửa tay.
- Mỗi rule mới phải có: mô tả, pattern detect được, mức độ, cách sửa,
  reference liên quan.
- Design language chuẩn thay đổi theo thời gian (Material 3 updates,
  iOS 26 Liquid Glass...) → references/ cần review định kỳ, ghi
  "last verified" date.
- pan-uiux KHÔNG thay pan-security: UI code vẫn phải qua security rules.
  Hai repo bổ sung nhau — có thể cài cả hai.
