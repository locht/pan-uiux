# PAN-UIUX Rules Index

Mỗi rule là một lớp chuẩn UI/UX cụ thể. Format: mô tả + pattern + mức độ +
cách sửa. Script trong `scripts/` là implementation deterministic; file này
là "rule" mà LLM đọc khi cần phán đoán ngữ cảnh.

## U01 — PLATFORM-DETECT (block)
Không viết UI khi chưa biết platform đích. Chạy `platform-detect.sh` hoặc
suy từ project files. Nếu ambiguous → hỏi user, không mặc định "kiểu web".
Script: `platform-detect.sh`. Fix: đọc `references/platform-matrix.md`.

## U02 — NATIVE-IDIOM (block sai platform / warn cross-platform)
Dùng design language chuẩn của platform: iOS → HIG, Android → Material 3,
Windows → Fluent, macOS → HIG, watch → glanceable, visionOS → spatial,
TV → 10-foot D-pad. Cấm bê navigation/gesture/component của platform này
sang platform khác (vd: bottom tab bar trên desktop admin, hamburger trên
watchOS).
Ref: `references/ios.md`, `android.md`, `desktop.md`, `watch.md`, `visionos.md`, `tv.md`, `cross-platform.md`.

## U03 — ACCESSIBILITY (block)
WCAG 2.2 AA tối thiểu: text contrast ≥ 4.5:1, mọi `<img>` có alt, mọi
control có accessible name, focus visible, keyboard operable, touch
target ≥ 44pt (iOS) / 48dp (Android) / ~24px+spacing (web), tôn trọng
prefers-reduced-motion và Dynamic Type/text scaling.
Script: `a11y-audit.sh`. Fix: `references/a11y-checklist.md`.

## U04 — TOKENS-NOT-HARDCODE (warn→block lặp lại)
Màu/spacing/typography/radius/shadow qua design tokens (CSS vars, tailwind
theme, MaterialTheme, Color asset...). Block: cùng 1 hex lặp ≥3 file mà
không có token. Warn: magic number px lẻ, `!important`, inline style
cho design property.
Script: `ui-lint.sh`. Fix: `references/design-tokens.md`.

## U05 — STATE-COVERAGE (warn)
Mọi màn hình/list/form phải có: loading (skeleton/spinner), empty
(illustration + CTA), error (message + retry), offline (banner + queue),
success feedback. Form phải có validation inline + summary.
Ref: `references/ux-patterns.md`.

## U06 — RESPONSIVE-ADAPTIVE (warn)
Web: breakpoint hợp lý (mobile-first), không fixed width > viewport,
image/media responsive, test ít nhất 320px/768px/1024px/1440px.
Mobile: xử lý orientation, safe-area-inset, foldable hinge.
Desktop: resizable window, min size hợp lý, multi-window.
Ref: `references/web.md`, `tablet.md`.

## U07 — MOTION-DISCIPLINE (warn)
Duration 150–300ms (micro-interaction), ≤400ms (transition màn hình);
easing standard; chỉ animate transform/opacity; LUÔN respect
`prefers-reduced-motion` / `accessibilityReduceMotion` / "Remove
animations". Không parallax nặng, không auto-play video nền.
Ref: `references/motion.md`.

## U08 — I18N-READY (warn)
Không hardcode chuỗi UI trong JSX/SwiftUI/Compose — đưa vào string
resource (i18n). Text phải chịu được: +30% length (DE/FR), RTL (AR/HE),
số/tiền/ngày theo locale. Không giả định tên 1 từ, không cắt text bằng
fixed width. Icon-only button phải có label.
Ref: `references/ux-patterns.md`.

## U09 — PERF-AS-UX (warn)
Ảnh: format hiện đại (webp/avif/heic), width descriptor, lazy-load dưới
fold. List >50 item: virtualize. Không fetch blocking render. Font:
`font-display: swap`, subset. Startup <3s trên mid-range device.
Ref: `references/web.md`, `ios.md`, `android.md`.

## U10 — PLATFORM-CHROME (block thiếu / warn thiếu)
Không che/bị che bởi: notch, Dynamic Island, status bar, home indicator
(safe-area-inset-*), Android system bars + gesture nav, Windows title
bar, macOS traffic lights, watchOS complications edge, visionOS ornaments.
Web fullscreen/PWA phải set `viewport-fit=cover` + safe-area.
Ref: tương ứng platform file.

## U11 — DEVICE-FORMAT (block sai form factor / warn thiếu)
Form factor đặc biệt có guideline RIÊNG: automotive (driver distraction
+ template bắt buộc + voice-first), kiosk/POS (touch-only + idle timeout),
e-ink (grayscale, không animation), smart display (ambient), handheld PC
(gamepad UI), foldable (hinge-aware). Không apply convention phone lên.
Detect capability runtime, không hardcode screen size.
Ref: `references/devices.md`.

## U12 — FRAMEWORK-IDIOM (warn)
Dùng convention của framework đích — React hooks rules, Compose state
hoisting + recomposition, SwiftUI declarative + @State, Flutter widget
tree, Vue `<script setup>`, Angular signals. Đừng fight framework
(disable tính năng cốt lõi để "tiện"). Bảng tra nhanh:
`references/frameworks.md`.

## U13 — MIGRATION-DISCIPLINE (warn)
Khi port UI sang platform khác: "dịch ngữ nghĩa" không "copy pixel" —
giữ brand/content/flows, thay idiom theo platform đích. Checklist theo
cặp platform: `references/migration.md`.
