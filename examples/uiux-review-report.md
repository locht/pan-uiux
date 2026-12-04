# PAN-UIUX Review Report

> Mẫu báo cáo review UI/UX. Script output + LLM judgment tổng hợp theo
> format này. Mọi finding phải có file:dòng + chuẩn vi phạm + cách sửa.

## Thông tin review

- **Project:** <tên>
- **Platform detect:** <kết quả platform-detect.sh>
- **Design language áp dụng:** <HIG / Material 3 / Fluent / web DS...>
- **Phạm vi:** <files/thư mục đã review>
- **Ngày:** <date>

## Tóm tắt

| Mức | Số lượng | Ghi chú |
|-----|----------|---------|
| 🔴 Block | n | Phải fix trước merge |
| 🟡 Warn | n | Nên cải thiện |
| 🟢 Đạt | n | OK |
| ⚪ N/A | n | Không áp dụng platform này |

## Findings

### 🔴 BLOCK

| # | File:dòng | Vấn đề | Chuẩn vi phạm | Cách sửa |
|---|-----------|--------|---------------|----------|
| 1 | src/App.tsx:42 | Touch target 32px < 44pt | HIG / WCAG 2.5.5 | Tăng padding/min-height |
| 2 | ... | ... | ... | ... |

### 🟡 WARN

| # | File:dòng | Vấn đề | Chuẩn vi phạm | Gợi ý |
|---|-----------|--------|---------------|-------|
| 1 | styles.css:18 | Hex #3b82f6 hardcode lặp 5 file | U04 tokens | Đưa vào --color-primary |

### 🟢 ĐẠT (điểm tốt — ghi nhận)

- <điều làm đúng, ví dụ: semantic colors, đủ 5 states, reduced-motion>

## Platform-specific notes

- <Nhận xét riêng cho platform: vd iOS swipe-back OK, Android edge-to-edge OK...>

## Giới hạn review

- Script chỉ bắt heuristic; contrast thật / focus order / screen-reader
  flow cần test thủ công hoặc axe/Lighthouse.
- Gesture, haptics, performance cần verify trên device thật.
- Không thay thế usability test với user thật.
