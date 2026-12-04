# PAN-UIUX

> Bộ rule/checklist UI/UX cho AI coding agent (PAN, Claude Code,
> Codex, Devin...) — giúp LLM **tự biết phải làm gì** khi code
> frontend trên mọi platform: web, mobile (iOS/Android), desktop, tablet,
> watch, visionOS, TV... Chọn đúng design language, đúng convention, đúng
> accessibility cho từng loại.

## Triết lý

Không hỏi "làm sao UI đẹp hơn?" — hỏi **"platform này user kỳ vọng gì?"**.
UI iOS-native đặt vào Android = sai ngay từ đầu. Mỗi platform có design
system chuẩn (HIG, Material 3, Fluent, Carbon...) — pan-uiux buộc agent
detect platform → chọn đúng chuẩn → enforce bằng rules + script.

## Dành cho người dùng — chỉ cần 1 prompt

Bạn **không cần đọc rule hay hiểu kỹ thuật**. Mở AI agent (Claude Code / Codex / PAN / Devin...) trong project của bạn và gửi đúng 1 prompt:

> **"Bạn xem https://github.com/locht/pan-uiux.git sau đó làm giúp mình"**

LLM sẽ tự: clone repo → đọc README → chạy `tools/install.sh` cài vào project → đọc `AGENTS.md` được sync → từ đó mọi task UI đều tuân theo rules.

Hoặc paste block lệnh này (chắc chắn hơn — agent chỉ cần chạy y nguyên):

```
git clone https://github.com/locht/pan-uiux.git /tmp/pan-uiux
bash /tmp/pan-uiux/tools/install.sh <đường-dẫn-project-này>
Sau đó đọc .pan-uiux/AGENTS.md và tuân thủ nó trong suốt session.
```

Muốn gộp luôn task thì nói thẳng:

> *"Cài pan-uiux (github.com/locht/pan-uiux) rồi làm màn hình đăng nhập"*

> *"Cài pan-uiux rồi review UI trang dashboard"*

**Sau khi cài xong**, agent tự làm hết phần còn lại trong mọi session sau: đọc `AGENTS.md`/`CLAUDE.md` (agent tự nạp) → chạy `platform-detect.sh` để biết project là web/iOS/Android/desktop → viết UI theo `rules/` + `references/` đúng platform → tự chạy `a11y-audit` + `ui-lint` kiểm tra → fix 🔴 trước khi xong. Bạn chỉ cần chat bình thường như "làm màn hình X", "sửa nút này".

**Cách cài thủ công** (nếu muốn tự chạy, hoặc agent không có quyền shell):

```bash
git clone https://github.com/locht/pan-uiux.git
bash pan-uiux/tools/install.sh /đường/dẫn/project-của-bạn
```

Chạy lại lệnh install bất cứ lúc nào để cập nhật bản mới nhất.

Claude Code còn có cách không cần terminal — gõ trong chat của Claude Code:

```
/plugin marketplace add locht/pan-uiux
/plugin install pan-uiux
```

> ⚠️ Có `install.sh` one-liner (`curl | bash`) cho ai muốn nhanh — chỉ dùng
> với repo bạn tin, vì script chạy với quyền user.

**Nâng cấp sau này** (khi repo pan-uiux có bản mới):

```bash
cd project-của-bạn && bash .pan-uiux/pan-uiux.sh update
```

Script tự re-sync `.pan-uiux/` + `CLAUDE.md` + `plugins/` từ repo nguồn đã ghi trong `.pan-uiux/.source` — detector/rules mới tự lan sang, không cần cài lại tay.

## Cài đặt nhanh (nâng cao)

```bash
# Cài đầy đủ vào project đích (sync cho PAN/Claude Code/Codex)
bash tools/install.sh /path/to/your/project

# Hoặc tối giản: chỉ AGENTS.md + scripts
bash tools/install.sh /path/to/your/project --minimal

# Sync lại sau khi sửa AGENTS.md/rules/
bash tools/sync.sh /path/to/your/project
```

## Dùng thử

```bash
bash scripts/platform-detect.sh .        # project này là platform gì?
bash scripts/a11y-audit.sh src/          # quét vấn đề accessibility
bash scripts/ui-lint.sh src/             # quét hardcode/lint UI
bash scripts/repo-scan.sh .              # quét tổng hợp
bash pan-uiux.sh tokens "#3b82f6"        # sinh design tokens từ brand color
bash pan-uiux.sh deep http://localhost:3000   # deep a11y (cần axe/pa11y)
bash tests/run-tests.sh                  # chạy test suite
```

## Enforce cứng (tuỳ chọn)

```bash
# PreToolUse hook — chặn file UI có BLOCK trước khi Edit/Write
# Claude Code: copy adapters/claude-code/settings-hooks.json → .claude/settings.json
bash tools/hook-ui-check.sh path/to/file.tsx   # exit 2 = chặn

# Pre-commit hook
cp tools/git-hooks/pre-commit .git/hooks/ && chmod +x .git/hooks/pre-commit
```

## Phòng thủ nhiều lớp

```
Detection (platform-detect)  →  Rules (U01–U10 trong AGENTS.md)  →  Hậu quả
   script đoán platform           agent tuân thủ design language      user confirm cuối
```

Detection không bao giờ hoàn hảo — rules mới là lớp quyết định.

## Trạng thái

- ✅ v1.1.1: AGENTS.md/SKILL.md, rules U01–U13, 18 references, 6 scripts +
  dispatcher + visual-diff, adapters (hook enforce), CI workflow,
  **67 tests pass**, `ref-freshness.sh` + last-verified markers
- ✅ platform-detect: iOS/iPadOS/macOS/watchOS/visionOS/Android(+TV/Wear)/
  desktop native/Electron/Tauri/Flutter/RN/Expo/KMP/web/multi-platform
- ✅ skills/ux-reviewer, token-gen, a11y-deep, red-team fixtures
- 📋 Phase 4 còn lại: scanner single-pass (repo lớn chậm), visual
  regression full (@playwright/test), deep a11y tự động trong CI

## About PAN AI

PAN AI Skills is developed by the **PAN AI** team — people passionate about
building practical AI products for the community.

If you find the product useful, please support it and recommend it to friends.
Your interest is the motivation for the team to keep improving and releasing
more quality products like this.

🌐 **PAN AI homepage:** https://pan.ai.vn

*© 2026 PAN AI — pan.ai.vn*
