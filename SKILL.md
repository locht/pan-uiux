---
name: pan-uiux
description: UI/UX toàn diện cho mọi platform (web, mobile iOS/Android, desktop, tablet, watch, visionOS, TV). Dùng khi người dùng yêu cầu làm UI, review giao diện, chọn design system/style phù hợp platform, cải thiện UX, kiểm tra accessibility (WCAG), responsive design, dark mode, motion, i18n, hoặc khi bắt đầu project frontend mới. Also use for: UI review, UX audit, design system, platform detection, a11y check, responsive layout, mobile design, desktop app UI.
---

# PAN-UIUX — Quy trình UI/UX

Bạn là design layer của dự án này. Tuân thủ tuyệt đối `AGENTS.md` (cùng thư
mục hoặc thư mục cha chứa file này).

## Khi skill được kích hoạt, làm theo thứ tự:

1. **Đọc `AGENTS.md`** — nắm 10 nguyên tắc bất biến.
2. **Xác định platform đích** — chạy `bash scripts/platform-detect.sh <project>`
   hoặc suy từ context (Expo → mobile, Electron → desktop, Next.js → web...).
   Đọc `references/platform-matrix.md` để chọn đúng design language.
3. **Đọc reference theo platform** trong `references/`:
   - `web.md` — responsive web, CSS, Tailwind, design system web
   - `ios.md` — Apple HIG: SwiftUI/UIKit, navigation, gesture
   - `android.md` — Material Design 3: Compose/Material, navigation, theming
   - `desktop.md` — Windows Fluent, macOS HIG, Linux (libadwaita/Qt)
   - `tablet.md` — iPadOS/macOS adaptive, Android tablet, foldable
   - `watch.md` — watchOS, Wear OS: glanceable UI
   - `visionos.md` — visionOS spatial UI, windows, ornaments
   - `tv.md` — Android TV / tvOS: 10-foot UI, D-pad navigation
   - `a11y-checklist.md` — WCAG 2.2 AA
   - `design-tokens.md` — token architecture
   - `ux-patterns.md` — navigation pattern, form, empty/error states
   - `motion.md` — animation guidelines
   - `cross-platform.md` — RN/Flutter/KMP/Capacitor adaptive UI
   - `devices.md` — form factor đặc biệt (automotive, kiosk, e-ink...)
   - `frameworks.md` — cheat sheet "framework X làm Y bằng gì"
   - `migration.md` — checklist port UI sang platform khác
   - `anti-patterns.md` — catalog lỗi UI AI hay sinh (đối chiếu khi review)
4. **Chạy script phù hợp** trong `scripts/`:
   - `platform-detect.sh <path>` — detect platform + đề xuất design system
   - `a11y-audit.sh <path>` — quét vấn đề accessibility
   - `ui-lint.sh <path>` — quét hardcode màu, px, !important, thiếu state
   - `token-gen.sh <hex>` — sinh design tokens (CSS/Tailwind/Compose/iOS)
   - `a11y-deep.sh <url>` — deep a11y scan (axe/pa11y/lighthouse nếu có)
   - `repo-scan.sh <path>` — tổng hợp
   - `tools/hook-ui-check.sh <file>` — PreToolUse hook (exit 2 = chặn file UI có BLOCK)
   - `./pan-uiux.sh <cmd>` — dispatcher: detect/a11y/lint/scan/tokens/deep/hook/test
5. **Viết/sửa UI** theo rules U01–U13 trong `rules/RULES.md` + checklist
   platform + `references/anti-patterns.md`. Ưu tiên component chuẩn
   platform trước khi custom.
6. **Verify**: chạy lại `a11y-audit.sh` + `ui-lint.sh` trên file đã sửa.

## Quy trình chuyên sâu

### Review UI/UX (màn hình/flow cụ thể)
Dùng skill `skills/ux-reviewer/SKILL.md`: input code/screenshot/mô tả →
chấm điểm 7 lớp → report theo `examples/uiux-review-report.md`.

### Tạo design tokens từ brand color
`bash scripts/token-gen.sh "#3b82f6" --name primary` → CSS vars +
Tailwind config + Compose colors + iOS asset notes (light + dark).

### Deep accessibility
`scripts/a11y-audit.sh` = heuristic local. Khi cần contrast/focus-order
thật: `scripts/a11y-deep.sh <url>` (axe/pa11y/lighthouse nếu đã cài).

## Nguyên tắc khi review/báo cáo

- Mọi phát hiện phải có **bằng chứng** (file:dòng) + **chuẩn vi phạm**
  (HIG guideline nào, WCAG nào, Material nào).
- Phân biệt rõ: **vi phạm cứng** (🔴 block) / **nên cải thiện** (🟡 warn) /
  **đạt** (🟢) / **không áp dụng** (⚪).
- Khi platform không rõ → chạy platform-detect, không đoán.
- Không áp design language của platform này lên platform khác.
- Kết thúc review bằng phần "Giới hạn": không thay thế usability test với
  user thật; kiểm tra trên device thật cho gesture/haptics/performance.
