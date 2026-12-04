# Web UI/UX Reference

> last-verified: 2026-12 (review định kỳ 6 tháng — xem PLAN.md)

> Responsive web, CSS architecture, design system web. Last verified: 2025.

## 1. Responsive foundation

- **Mobile-first**: viết base style cho mobile, `min-width` media query
  mở rộng lên. Không `max-width` trừ khi thật cần.
- Breakpoint gợi ý (không phải luật): 640 / 768 / 1024 / 1280 / 1536px.
  Container query (`@container`) ưu tiên hơn viewport query khi có thể.
- Test tối thiểu: 320px (iPhone SE cũ), 375px, 768px (tablet dọc),
  1024px (tablet ngang/laptop nhỏ), 1440px (desktop).
- Không fixed width > viewport; `max-width: 100%` cho media;
  `clamp()` cho fluid typography.

## 2. Viewport & safe area (bắt buộc)

```html
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
```

- `viewport-fit=cover` để dùng được `env(safe-area-inset-*)`.
- Padding bottom cho fixed bottom-nav: `padding-bottom: calc(env(safe-area-inset-bottom) + 12px)`.
- PWA/standalone: kiểm tra `display-mode` và notch trên iOS Safari.

## 3. Design system web — chọn theo repo

Thứ tự ưu tiên khi repo CHƯA có DS:

| Tình huống | Đề xuất |
|------------|---------|
| App hiện đại, custom brand | **Tailwind CSS + shadcn/ui** (copy-in components, sở hữu code) |
| Enterprise/enterprise-look | **Material Web** hoặc **Fluent UI React** hoặc **Carbon** |
| Admin/dashboard nặng | **Ant Design** / **Mantine** / shadcn + TanStack Table |
| E-commerce | DS của platform commerce hoặc Tailwind custom |
| Cần strict a11y | shadcn/Radix (a11y built-in) > custom từ đầu |

**CẤM:** tự viết design system mới khi repo đã có DS; trộn 2 DS trong 1 app;
import Material + Ant + shadcn cùng lúc.

## 4. CSS architecture rules

- Tokens: CSS custom properties cho màu/spacing/radius/shadow/font.
  Đặt ở `:root` + `[data-theme="dark"]`.
- Không `!important` (trừ override lib bắt buộc, kèm comment).
- Không inline style cho layout/design — chỉ cho giá trị dynamic từ data.
- Utility-first (Tailwind) hoặc BEM/CSS-modules — chọn 1, theo repo.
- Dark mode: semantic tokens (`--bg`, `--surface`, `--text-primary`),
  không đảo màu thủ công từng component.

## 5. Typography

- Base 16px, line-height 1.5, measure 65–75ch cho body.
- Scale ratio 1.25 (major third) trở lên; giới hạn ~6 size trên 1 trang.
- `font-display: swap` + subset font; system font stack là lựa chọn
  performance tốt nhất.
- `font-variant-numeric: tabular-nums` cho số liệu/bảng giá.

## 6. Interaction & states

- Hover chỉ là enhancement — touch device không có hover:
  mọi action phải accessible không cần hover.
- Focus-visible ring rõ ràng (≥2px, contrast cao) — KHÔNG `outline: none`
  nếu không thay bằng focus style khác.
- `cursor: pointer` cho mọi clickable; `cursor: not-allowed` cho disabled.
- Loading: skeleton > spinner cho content; spinner chỉ cho action nhỏ.
- Transition 150–250ms, ease-out cho enter, ease-in cho exit.

## 7. Forms

- Label luôn hiển thị (không placeholder-as-label).
- Inline validation sau khi blur; error text dưới field + `aria-describedby`.
- Submit button disabled khi invalid NHƯNG vẫn giải thích tại sao.
- `autocomplete`/`inputmode` đúng (`email`, `tel`, `numeric`, `search`).
- Đừng reset form sau submit lỗi; giữ data user nhập.

## 8. Performance-as-UX

- Ảnh: `<picture>`/`srcset`, webp/avif, `loading="lazy"` dưới fold,
  `width`/`height` attrs chống CLS.
- List >50 items: virtualize (react-window, tanstack virtual...).
- Font preload critical; tránh layout shift (CLS < 0.1).
- Bundle: code-split route; defer non-critical JS.
- INP < 200ms, LCP < 2.5s, CLS < 0.1 (Core Web Vitals).

## 9. SEO & social (nếu public-facing)

- Semantic HTML: `<main>`, `<nav>`, `<article>`, heading đúng thứ tự.
- Meta description, OG tags, canonical.
- JSON-LD structured data khi phù hợp.

## 10. Checklist nhanh trước khi merge UI web

- [ ] 320px không vỡ layout
- [ ] Keyboard-only đi hết được (Tab order hợp lý)
- [ ] Contrast AA, focus visible
- [ ] Dark mode đúng (nếu có)
- [ ] `prefers-reduced-motion` được tôn trọng
- [ ] Loading/empty/error/offline states
- [ ] Text dài (+30%) không vỡ
- [ ] Ảnh có alt + lazy + dimension
