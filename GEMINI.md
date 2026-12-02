# AI Review Extension

Use the local `ai-review` command when the user asks for multi-agent review of a file, diff, plan, technical decision, or project artifact.

Prefer the two service levels (`-l padrao` for core frontier models `codex,claude,agy`; `-l intenso` for full multi-provider fan-out `codex,claude,agy,gemini,kimi,cursor,qwen`; `-l fast` for quick pre-commit checks) and bundled templates (`pr-review`, `security`, `architecture`, `plan-review`) when appropriate. See `docs/reference.md`.

Before running `ai-review`, confirm the target, selected level/agents, system instruction or template, prompt focus, and that the content may be sent to external AI providers. Use `ai-review --doctor` to diagnose CLI/auth readiness.

After the command runs, synthesize consensus, disagreements, prioritized actions, and any agent failures.
