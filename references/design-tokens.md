# Design Tokens Reference

> last-verified: 2026-12 (review định kỳ 6 tháng — xem PLAN.md)

> Tokens là "source of truth" cho mọi visual decision. Hardcode màu/spacing
> là nợ kỹ thuật giết dark mode, theme, và consistency. Last verified: 2025.

## 1. Token taxonomy

```
Primitive tokens (raw values)          →  --blue-500: #3b82f6
        ↓
Semantic tokens (purpose)              →  --color-primary: var(--blue-500)
        ↓
Component tokens (specific)            →  --button-bg: var(--color-primary)
```

- **Primitive**: giá trị thô (palette màu, spacing scale, type scale).
- **Semantic**: vai trò (primary, surface, error, on-surface) —
  đây là tầng component nên dùng.
- **Component**: override riêng cho component đặc biệt.

Đổi theme/dark mode = đổi giá trị semantic, KHÔNG sửa component.

## 2. Naming convention

```
--color-{role}-{variant}     --color-primary, --color-surface-raised
--space-{n}                  --space-4 (=16px nếu base 4px)
--radius-{size}              --radius-sm/md/lg/full
--font-{role}                --font-body, --font-display
--text-{size}                --text-sm/base/lg
--shadow-{level}             --shadow-sm/md/lg
--duration-{fast/base/slow}  --duration-fast (150ms)
--ease-{name}                --ease-standard
```

## 3. Spacing scale

- Base 4px (hoặc 8pt trên Apple platforms): 4, 8, 12, 16, 24, 32, 48, 64.
- Component padding theo scale — không giá trị lẻ (13px, 17px).
- Layout gap nhất quán: cùng loại layout → cùng gap token.

## 4. Color tokens tối thiểu

```
--color-bg / --color-surface / --color-surface-raised
--color-text-primary / --color-text-secondary / --color-text-disabled
--color-border / --color-divider
--color-primary / --color-on-primary
--color-secondary / --color-accent
--color-error / --color-error-bg / --color-on-error
--color-success / --color-warning / --color-info
```

Dark mode = redefine semantic tokens, giữ nguyên component code.

## 5. Per-platform token implementation

| Platform | Cơ chế |
|----------|--------|
| Web (Tailwind) | `tailwind.config` theme extend → CSS vars trong `@layer base` |
| Web (vanilla) | CSS custom properties `:root` + `[data-theme]` |
| iOS SwiftUI | Asset catalog colors (Any/Dark appearances) + `Color("name")`; spacing qua constants/enum |
| Android Compose | `MaterialTheme.colorScheme` + `CompositionLocal` custom; dimens qua `dimens.xml` hoặc tokens object |
| Flutter | `ThemeData` + `ColorScheme` + constants class |
| React Native | StyleSheet + theme context; hoặc NativeWind/Tamagui |
| Desktop (WinUI) | XAML resource dictionaries + ThemeDictionaries |
| Desktop (macOS) | Asset catalog + semantic colors (NSColor) |

## 6. Rules

- **Cấm** hex/rgb literal trong component UI — phải qua token.
  Ngoại lệ: primitive palette file định nghĩa tokens.
- Cấm magic number: `padding: 13` → `padding: var(--space-3)`.
- Cấm `!important` override token — fix token nếu token sai.
- Alpha/opacity: định nghĩa sẵn surface overlay tokens
  (`--color-overlay`), không `rgba(0,0,0,0.5)` rải rác.
- Gradient/đổ bóng: token hóa level, không mỗi chỗ một shadow khác.
- Khi design đổi → đổi token value ở 1 chỗ, toàn app đổi theo.

## 7. Dark mode checklist

- [ ] Mọi surface/text/border có dark variant
- [ ] Elevation trên dark: surface sáng hơn theo level (Material) hoặc
      shadow vẫn dùng được (iOS/macOS)
- [ ] Ảnh/logo có bản dark nếu cần
- [ ] Contrast AA trên cả 2 mode — check cả ảnh chụp thật
- [ ] `prefers-color-scheme` / system setting respect
- [ ] Theme switch không FOUC (inline script set theme trước paint)

## 8. Khi nào được hardcode

- Giá trị thật sự unique 1 chỗ (ví dụ logo gradient cụ thể) — đặt tên
  token riêng, không dùng chung.
- Third-party widget không theme được — wrap trong class override tập trung.
- Placeholder/mock data — đánh dấu rõ sẽ thay bằng token sau.
