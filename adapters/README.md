# Adapters — tích hợp & hook enforce cho từng tool

Mô hình file+script là "lời khuyên" cho agent. Để **chặn cứng** UI xấu
(hardcode màu, thiếu a11y) cần hook/policy ở execution boundary của từng tool.

## claude-code/settings-hooks.json

PreToolUse hook chạy `tools/hook-ui-check.sh` trước mọi Edit/Write/MultiEdit
trên file UI (`*.html|jsx|tsx|vue|svelte|css|scss|swift|kt|dart`).
Exit code 2 = chặn tool call. Copy vào `.claude/settings.json` của project.

## codex/

Codex đọc `AGENTS.md` native — không cần file riêng. Enforcement cứng nằm ở
sandbox flags khi chạy codex CLI + AGENTS.md rules (đã sync) cho phần
"lời khuyên". UI-lint chạy thủ công qua `scripts/ui-lint.sh`.

## pan/ (pan-work)

PAN là agent desktop tự xây — integration theo 3 lớp:

- **Skills**: nạp `.pan-uiux/` như skill pack — AGENTS.md + SKILL.md +
  scripts + references self-contained.
- **Rules**: AGENTS.md project context (agent đọc khi làm việc trong repo).
- **Enforcement**: hard guardrail nằm ở BE tool-execution boundary —
  pan-uiux scripts có thể được BE gọi deterministic trước khi admit
  file-write (ui-lint trên content sắp ghi → chặn hex hardcode/font<12px;
  a11y-audit trên content sắp ghi → chặn img thiếu alt).

Nguyên tắc giống pan-security: scanner deterministic chạy ở BE/main process
(không qua LLM), LLM chỉ nhận verdict + evidence.

## Lưu ý

Hook/policy coverage khác nhau giữa các tool — kiểm tra docs từng tool
trước khi dựa vào hook làm lớp chặn chính. File-only plugin không cưỡng chế
được hành động; guardrail trong AGENTS.md là lớp "lời khuyên", hook/policy
mới là lớp chặn.
