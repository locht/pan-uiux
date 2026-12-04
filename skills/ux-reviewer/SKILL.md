---
name: ux-reviewer
description: Review UI/UX chuyên sâu — screenshot hoặc code → report theo chuẩn platform. Dùng khi cần review màn hình cụ thể, so sánh với design guideline, hoặc audit UX trước release. Kết hợp pan-uiux rules + references.
---

# UX-REVIEWER — Quy trình review UI/UX chuyên sâu

Skill này là "lớp phán đoán" nằm trên pan-uiux: scripts bắt heuristic,
skill này làm review có chiều sâu — đọc code/screenshot, đối chiếu
standards, đánh giá UX tổng thể.

## Input skill nhận

1. **Code** (file/thư mục) — đọc trực tiếp, chạy a11y-audit + ui-lint.
2. **Screenshot/mockup** — phân tích visual: hierarchy, spacing, contrast,
   alignment, platform convention.
3. **Mô tả flow** — review UX flow bằng text (onboarding, checkout...).

## Quy trình review (theo thứ tự)

### Bước 1 — Xác định platform & context

- Chạy `scripts/platform-detect.sh` nếu có project.
- Hỏi/xác định: platform đích, design system đang dùng, user persona
  chính, device chính user dùng.

### Bước 2 — Thu thập signal deterministic

```bash
bash scripts/a11y-audit.sh <path>   # heuristic a11y
bash scripts/ui-lint.sh <path>      # tokens/hardcode/lint
bash scripts/repo-scan.sh <path>    # tổng hợp + platform-detect
```

### Bước 3 — Review theo lớp (mỗi lớp một pass riêng)

| Lớp | Câu hỏi | Reference |
|-----|---------|-----------|
| **Platform fit** | UI có đúng idiom platform? Navigation/gesture/input đúng chuẩn? | platform file tương ứng |
| **Visual hierarchy** | Eye đi đâu trước? CTA chính có nổi? Density phù hợp? | platform file + anti-patterns |
| **Accessibility** | Contrast, target size, label, focus, motion, text scale? | a11y-checklist.md |
| **States** | Loading/empty/error/offline/success đủ? | ux-patterns.md |
| **Content/microcopy** | Nút label rõ? Error nói cách sửa? Text i18n-ready? | ux-patterns.md §10 |
| **Responsive** | 320px→1440px; orientation; safe-area; foldable? | web.md/tablet.md |
| **Performance-feel** | List có jank? Ảnh nặng? Transition mượt? | AGENTS.md #10 |
| **Consistency** | Cùng loại element → cùng style? Token dùng đúng? | design-tokens.md |

### Bước 4 — Chấm điểm & report

Chấm mỗi lớp 1–5, nặng nhất quyết định verdict:

```
Platform fit:      __/5
Visual hierarchy:  __/5
Accessibility:     __/5
States:            __/5
Content:           __/5
Responsive:        __/5
Consistency:       __/5
```

Report theo `examples/uiux-review-report.md`:
- 🔴 BLOCK: vi phạm cứng (a11y fail, sai platform idiom, thiếu state bắt buộc)
- 🟡 WARN: nên cải thiện
- 🟢 ĐẠT
- Kèm: file:dòng/screenshot region + chuẩn vi phạm + cách sửa cụ thể

### Bước 5 — Đề xuất ưu tiên

Không list 20 vấn đề ngang hàng — xếp theo impact:
1. BLOCK trước (a11y + platform sai)
2. Ảnh hưởng user nhiều nhất (states, navigation)
3. Polish (spacing, microcopy, motion)

## Nguyên tắc review

- **Evidence bắt buộc**: mọi nhận xét kèm file:dòng hoặc vùng screenshot.
- **Chuẩn vi phạm ghi rõ**: "HIG §Navigation", "WCAG 1.4.3", "M3 Touch target".
- **Không review theo gu cá nhân** — mọi góp ý neo vào standard hoặc
  heuristic đã viết trong references/.
- **Positive feedback cụ thể**: ghi nhận điểm làm tốt (không chỉ chê).
- **Kết thúc bằng Giới hạn**: review tĩnh ≠ usability test; cần device
  thật cho gesture/haptics/performance.

## Ví dụ verdict

> "Màn Settings iOS: Tab bar đúng HIG ✅, nhưng dùng Material FAB (🔴 A4
> anti-pattern — iOS không có FAB), touch target nút 'Xóa' 32pt <44pt
> (🔴 U03), thiếu empty state khi chưa có data (🟡 U05). Score: Platform
> 3/5, A11y 2/5 → cần fix trước release."
