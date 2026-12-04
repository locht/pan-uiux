# Codex adapter

Codex (OpenAI) đọc `AGENTS.md` ở root repo **native** — không cần file config
riêng. `tools/sync.sh` đã xử lý:

- Repo chưa có `AGENTS.md` → sync tạo mới từ pan-uiux AGENTS.md.
- Repo đã có `AGENTS.md` → KHÔNG ghi đè; merge thủ công từ
  `.pan-uiux/AGENTS.md` (bản copy luôn được sync sẵn).

## Enforcement cứng (ngoài file rules)

Phần "lời khuyên" do AGENTS.md đảm nhiệm. Với UI code:

- Trước khi approve edit file UI → chạy thủ công:
  `bash scripts/a11y-audit.sh <file>` và `bash scripts/ui-lint.sh <file>`
- Hook `tools/hook-ui-check.sh` có thể port sang approval hook nếu Codex
  hỗ trợ trên phiên bản đang dùng (đọc JSON stdin, exit 2 = chặn).

## Workflow khuyến nghị

1. `platform-detect.sh` khi bắt đầu task UI → chọn đúng reference.
2. Viết UI theo rules/RULES.md + checklist platform.
3. `repo-scan.sh` trước khi kết thúc task có ghi file UI.
