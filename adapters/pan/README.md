# PAN adapter (pan-work)

PAN là agent desktop nội bộ — tích hợp pan-uiux theo 3 lớp:

## 1. Skill pack (đã có sẵn qua sync.sh / install.sh)

`tools/sync.sh` sinh `plugins/pan-uiux/` self-contained:
`SKILL.md` + `AGENTS.md` + `scripts/` + `references/`.
`install.sh --minimal` sinh `.pan-uiux/` (AGENTS.md + scripts).

PAN nạp skill qua conversation capabilities (`skills` field sync tới BE).
Khi BE hỗ trợ custom skill pack: đăng ký `plugins/pan-uiux/skills/pan-uiux/SKILL.md`
làm 1 skill, scripts đi kèm làm deterministic tools.

## 2. Rules layer

AGENTS.md của project được agent đọc khi làm việc trong repo — guardrail
"lời khuyên" (10 nguyên tắc: platform-first, native idiom, a11y, tokens,
states, responsive, motion, i18n, perf, platform-chrome) áp dụng ngay khi cài.

## 3. Enforcement layer (mục tiêu Phase 3)

PAN có **thật sự execution boundary** — tool_call đi qua BE admission trước
khi chạy. Điểm tích hợp đề xuất (theo thứ tự ưu tiên):

| Lớp | Vị trí | pan-uiux đóng vai trò |
|-----|--------|------------------------|
| File-write guard | trước khi ghi file UI | `ui-lint` trên content sắp ghi → chặn hex hardcode, font <12px, !important lặp |
| A11y gate | trước khi ghi file UI | `a11y-audit` trên content sắp ghi → chặn img thiếu alt, onClick không keyboard, chặn zoom |
| Platform hint | đầu session/task | `platform-detect` → inject design-language hint vào context |
| Approval UX | `agent.approval_request` event | hiển thị UI-quality badge từ scanner output cạnh nút Approve |
| Periodic audit | scheduled/background | `repo-scan` định kỳ trên UI files → review queue |

Nguyên tắc: scanner deterministic chạy ở BE/main process (không qua LLM),
LLM chỉ nhận verdict + evidence + reference cần đọc.
