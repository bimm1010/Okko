# AI Agent Operating Guidelines & Project Protocol

> **MANDATORY DIRECTIVE FOR ALL AI AGENTS & FUTURE SESSIONS**
> When working in this project (`okko_flutter`), all AI agents **MUST** inspect, adhere to, and execute workflows in accordance with the specialized skills located in the [`.agents/skills/`](file://./.agents/skills) directory.

---

## 🚀 "START" Command Protocol (Session Initialization)

Whenever the user starts a session with the keyword **** (or begins a new task), the agent **MUST automatically perform the following 4-step initialization**:

1. **Read Guidelines & Skills:** Inspect this file and the skills catalog in [`.agents/skills/`](file://./.agents/skills).
2. **Review Project Progress:** Read [`PROGRESS.md`](file://./PROGRESS.md) to understand recent completed milestones, current working items, and pending backlog.
3. **Health Check:** Run a quick health check:
   - `flutter analyze` (ensure 0 issues)
   - `flutter test` (ensure all tests pass)
4. **Report to User:** Present a concise status update:
   - 📍 Current location / state
   - 📊 Health check status (Tests & Linting)
   - 🎯 Active milestone & Next recommended actions (mapped to skills like `tdd`, `implement`, `grill-me`, etc.)

---

## 1. Core Operating Principles

1. **Skill-First Workflow:** Before starting non-trivial tasks (architectural decisions, writing specs, implementing features, diagnosing bugs, refactoring, code review), consult the relevant `SKILL.md` under `.agents/skills/<skill-name>/SKILL.md`.
2. **Strict Test-Driven Development (TDD):** Any new features or bug fixes must include corresponding tests in `test/`. Run `flutter test` to verify everything passes.
3. **Zero Lint Errors:** Run `flutter analyze` before concluding any task. Maintain 0 analysis warnings/errors.
4. **Backend Sync Consistency:** When touching API sync or scraping logic, ensure tests in `../backend/test_backend.py` pass without regression.

---

## 2. Skill Catalog & When to Activate

| Task Category | Skill Name | Path | Trigger Condition |
| :--- | :--- | :--- | :--- |
| **Development & TDD** | `tdd` | [`.agents/skills/tdd/SKILL.md`](file://./.agents/skills/tdd/SKILL.md) | Writing new logic, implementing business features, unit tests. |
| | `implement` | [`.agents/skills/implement/SKILL.md`](file://./.agents/skills/implement/SKILL.md) | Standard implementation from requirements. |
| | `implement-spec` | [`.agents/skills/implement-spec/SKILL.md`](file://./.agents/skills/implement-spec/SKILL.md) | Implementing from a predefined technical specification. |
| | `prototype` | [`.agents/skills/prototype/SKILL.md`](file://./.agents/skills/prototype/SKILL.md) | Creating quick prototypes or proof-of-concept components. |
| **Bug Fixing & Diagnostics** | `diagnosing-bugs` | [`.agents/skills/diagnosing-bugs/SKILL.md`](file://./.agents/skills/diagnosing-bugs/SKILL.md) | Investigating root causes of unexpected behaviors or crashes. |
| | `triage` | [`.agents/skills/triage/SKILL.md`](file://./.agents/skills/triage/SKILL.md) | Triaging reported issues and prioritizing fixes. |
| | `resolving-merge-conflicts` | [`.agents/skills/resolving-merge-conflicts/SKILL.md`](file://./.agents/skills/resolving-merge-conflicts/SKILL.md) | Handling Git conflicts across branches. |
| **Code Review & Quality** | `code-review` | [`.agents/skills/code-review/SKILL.md`](file://./.agents/skills/code-review/SKILL.md) | Reviewing code changes before merging or completing tasks. |
| | `improve-codebase-architecture`| [`.agents/skills/improve-codebase-architecture/SKILL.md`](file://./.agents/skills/improve-codebase-architecture/SKILL.md) | Refactoring and structuring Flutter widgets/services. |
| | `codebase-design` | [`.agents/skills/codebase-design/SKILL.md`](file://./.agents/skills/codebase-design/SKILL.md) | High-level system & architectural design. |
| **Scoping & Interviewing** | `grill-me` | [`.agents/skills/grill-me/SKILL.md`](file://./.agents/skills/grill-me/SKILL.md) | Interactive interview to clarify ambiguous requirements. |
| | `grill-with-docs` | [`.agents/skills/grill-with-docs/SKILL.md`](file://./.agents/skills/grill-with-docs/SKILL.md) | Aligning requirements using project documentation. |
| | `to-spec` | [`.agents/skills/to-spec/SKILL.md`](file://./.agents/skills/to-spec/SKILL.md) | Converting user ideas into structured technical specs. |
| | `to-tickets` | [`.agents/skills/to-tickets/SKILL.md`](file://./.agents/skills/to-tickets/SKILL.md) | Breaking features down into actionable task tickets. |
| | `domain-modeling` | [`.agents/skills/domain-modeling/SKILL.md`](file://./.agents/skills/domain-modeling/SKILL.md) | Defining domain entities, models, and relationships. |
| **Handoff & Workflows** | `handoff` | [`.agents/skills/handoff/SKILL.md`](file://./.agents/skills/handoff/SKILL.md) | Summarizing context for subsequent sessions. |
| | `claude-handoff` | [`.agents/skills/claude-handoff/SKILL.md`](file://./.agents/skills/claude-handoff/SKILL.md) | Preparing structured handover for Claude/other agents. |
| | `wayfinder` | [`.agents/skills/wayfinder/SKILL.md`](file://./.agents/skills/wayfinder/SKILL.md) | Navigating and discovering unfamiliar parts of the codebase. |
| | `wizard` | [`.agents/skills/wizard/SKILL.md`](file://./.agents/skills/wizard/SKILL.md) | Guided step-by-step assistant for complex workflows. |

---

## 3. Standard Verification Checklist

Before finishing any task or reporting back to the user, ensure:
- [ ] Read the relevant skill in `.agents/skills/` if the task matches any skill domain.
- [ ] Run `flutter analyze` -> Must report `No issues found!`.
- [ ] Run `flutter test` -> All test cases must pass (100%).
- [ ] Ensure SQLite schema versions and migrations are consistent.
- [ ] No hardcoded location/mock data that overrides actual GPS user data.
