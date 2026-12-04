# UX Patterns Reference — Navigation, Forms, States

> last-verified: 2026-12 (review định kỳ 6 tháng — xem PLAN.md)

> Pattern xuyên platform: cấu trúc màn hình, states, empty/error.
> Platform-specific navigation xem file platform tương ứng.

## 1. Information architecture

- **Một màn = một mục đích chính.** Nếu màn cần 2 CTA ngang hàng →
  có thể là 2 màn.
- **Progressive disclosure**: hiện info cần thiết trước; "Show more"
  cho phần còn lại — đừng nhồi mọi thứ lên 1 màn.
- **Recognition > recall**: hiện options thay vì bắt user nhớ
  (dropdown, suggestions) khi có thể.

## 2. Navigation patterns theo loại app

| Loại app | Pattern phù hợp |
|----------|-----------------|
| Content/feed (social, news) | Tab bar/bottom nav 3–5 section; infinite scroll + pull refresh |
| Task/tool (editor, camera) | Ít nav — focus vào canvas; toolbar + contextual panels |
| Commerce | Category nav + search prominent; cart persistent |
| Productivity (notes, tasks) | List-detail; sidebar folders/tags; quick capture |
| Admin/dashboard | Sidebar nav trái + breadcrumb + dense tables; ⌘K command palette |
| Onboarding | Linear steps có progress; skip luôn available |
| Settings | Grouped list theo category; search settings (desktop/web) |

## 3. Form patterns

- **Inline validation**: validate khi blur/submit — không validate
  từng keystroke gây khó chịu (trừ format rõ ràng như email).
- **Error summary**: form dài → summary lỗi trên đầu + link tới field.
- **Smart defaults**: prefill từ context; optional fields sau required.
- **Destructive actions**: không đặt cạnh action thường; confirm dialog
  nói rõ hậu quả ("Xóa 128 file?"); undo khi có thể thay confirm.
- **Long form**: chia section có progress; lưu draft tự động.
- **Password**: show/hide toggle; strength meter chỉ khi tạo mới;
  paste hoạt động.

## 4. State patterns — BẮT BUỘC đủ 5

```
LOADING → SUCCESS → CONTENT
    ↓        ↓
  ERROR → RETRY
    ↓
 EMPTY (first use / no results)
OFFLINE (banner + queued actions)
PERMISSION-DENIED (giải thích + CTA settings)
```

- **Loading**: skeleton screen cho content layout (biết trước shape);
  spinner cho action <1s. Không blank screen >300ms.
- **Empty state**: illustration/icon + headline ("Chưa có gì ở đây")
  + giải thích ngắn + CTA ("Tạo mới"). Empty do filter khác empty do
  chưa có data — message phải phân biệt.
- **Error**: nói rõ chuyện gì xảy ra + user làm được gì
  ("Không tải được — kiểm tra mạng" + nút Thử lại). Không "Error 500".
- **Offline**: banner persistent nhưng không block đọc cached content;
  action ghi → queue + báo "sẽ gửi khi có mạng".
- **Success**: feedback ngắn (toast/snackbar/haptic) — không modal
  "Thành công!" trừ khi thật sự cần confirm.

## 5. List patterns

- Pull-to-refresh (mobile) / refresh button (desktop).
- Infinite scroll cho browse; pagination cho data nặng/admin.
- Item actions: swipe actions (mobile), context menu (desktop),
  overflow "⋯" (web).
- Selection: checkbox cho multi-select bulk action; highlight rõ.
- Empty search result: "Không tìm thấy X" + gợi ý + clear filter.

## 6. Search patterns

- Search prominent trên app có search là feature chính.
- Autocomplete/suggestions sau 2–3 ký tự; recent searches.
- Filter/sort hiển thị rõ đang áp dụng; clear-all dễ.
- Search results: highlight match, show context snippet.

## 7. Modal/dialog patterns

| Loại | Dùng khi | Tránh khi |
|------|----------|-----------|
| Alert/dialog | Blocking decision, destructive confirm | Info có thể inline |
| Bottom sheet (mobile) | Secondary action, picker, share | Task flow dài |
| Side panel/drawer | Contextual detail, filters (desktop/tablet) | Mobile (chiếm hết màn) |
| Full-screen | Immersive task (edit, camera) | Simple confirm |
| Popover/tooltip | Contextual help, preview | Nội dung quan trọng |

- Mọi modal phải có: title nói rõ, đường đóng rõ, Esc/backdrop click
  đóng (trừ destructive confirm).
- Focus trap trong modal; trả focus về trigger khi đóng.

## 8. Notification/feedback patterns

- Toast/snackbar: transient <5s, không cho action quan trọng.
- Banner: persistent issue (offline, maintenance).
- Badge: count trên icon — chỉ cho attention cần thiết.
- Push notification: chỉ khi user opt-in + có giá trị thật; deep link
  đúng context, không phải home screen.

## 9. Onboarding

- Value-first: show app làm được gì trong 3 screen đầu.
- Permission asks SAU khi user thấy giá trị (contextual).
- Skip luôn available; không bắt account creation trước khi try.
- Không carousel 10 màn — 3–4 screen đủ.

## 10. Microcopy principles

- Nút label = verb + object: "Lưu thay đổi", "Xóa tài khoản" —
  không "OK"/"Submit" trần.
- Error message: [điều gì sai] + [cách sửa] — không đổ lỗi user.
- Empty state headline nói trạng thái, body nói action tiếp theo.
- Giọng nhất quán theo brand; CTA primary chỉ 1 per view.
