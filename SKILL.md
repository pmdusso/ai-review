---
name: ai-review
description: Use when the user wants multi-agent AI review of a file, plan, technical decision, diff, or project artifact through the local ai-review CLI, including choosing service levels (standard/intense) or agents, preparing safe prompts, confirming external data sharing, running reviews, and synthesizing consensus, disagreements, and prioritized follow-up actions.
---

# AI Review

Use the local `ai-review` command to request feedback from multiple frontier AI agent CLIs in parallel.

Two primary service levels (`-l` / `-a`), both backed by frontier models:

- **`standard` (`padrao` / `default` / `balanced`)** → `codex,claude,agy` (`gpt-6.2-astra`, `claude-opus-5-5`, `gemini-4-carbon-high` at `high` effort; auto-falls back to `gemini` on VMs without `agy`). Default for PRs, specs, and day-to-day plans.
- **`intense` (`intenso` / `full` / `all`)** → `codex,claude,agy,gemini,kimi,cursor,qwen` (all installed ecosystems — adds Gemini 3.1 Pro, Kimi K3.1 Pro, Grok 4.7 via Cursor, and Qwen4-Max — with `xhigh`/`max` effort). Use for high-stakes architecture, critical plans, or security reviews.
- **`fast` (`rapido`)** → `agy` (`gemini-4-hydrogen-medium`, with automatic fallback) for pre-commit / quick iteration.

Projects may ship `.ai-review/config.yaml` (YAML + `yq`) with default `level`, `agents`, `template`, `timeout_seconds`, `redact`, `models`, and `effort`. CLI flags always win.

Full flag/preset/config reference: [docs/reference.md](docs/reference.md).

## Workflow

1. Identify the review target: file, stdin content, decision, plan, or diff.
2. Inspect the target enough to understand scope and avoid sending unnecessary material.
3. Confirm with the user before sending content to external providers. Include:
   - target path or content summary;
   - selected service level (`padrao` vs `intenso`) or explicit agents;
   - system instruction or template (`-t`);
   - prompt focus.
4. Use Brazilian Portuguese for prompts unless the user asks otherwise.
5. Prefer narrow, focused reviews for large documents or codebases.
6. Run `ai-review --doctor` or `ai-review --dry-run` first when validating agent availability, auth, or prompt size.
7. Prefer bundled templates when they fit: `security`, `architecture`, `pr-review`, `plan-review`.
8. Execute the review.
9. Synthesize the output into:
   - consensus;
   - disagreements;
   - prioritized suggested actions;
   - notable failures or stderr from individual agents.

## Commands

Standard review (default = `padrao`):

```bash
ai-review -f <file> -t pr-review
ai-review -f <file> -l padrao -s "<system instruction>" -p "<optional prompt focus>"
```

Intense review (all ecosystems + max effort):

```bash
ai-review -f plan.md -t plan-review -l intenso
```

Review stdin or git diff:

```bash
git diff dev...HEAD | ai-review -t pr-review -l padrao
ai-review -f <file> -d -t pr-review
```

Select specific agents or combine level + explicit agents:

```bash
ai-review -f docs/ARCHITECTURE.md -t architecture -a codex,claude,kimi
ai-review -f docs/ARCHITECTURE.md -t security -l intenso -a codex,claude,qwen
```

Diagnostics & flags:

```bash
ai-review --doctor           # Checks CLIs, versions, models, and auth readiness
ai-review --list-agents      # Lists models, efforts, and env overrides
ai-review --dry-run          # Shows resolved agents/models/bytes without calling APIs
ai-review --redact           # Redacts secrets into [REDACTED] instead of aborting
ai-review -o report.md       # Saves final unified markdown report
ai-review --keep-results
ai-review --timeout 900
```

Use `--allow-secrets` only when the user explicitly confirms that sending possible secrets to external providers is intentional.

## Safety

The script scans for common secret patterns before sending content. If it detects possible secrets, do not bypass the warning unless the user explicitly authorizes it. In non-interactive environments, prefer `--redact`.

Do not send secrets, personal sensitive data, regulated data, private customer data, or proprietary material to external providers unless the user has confirmed that this is allowed.

## Setup Reference

If `ai-review` or agent CLIs are missing or unauthenticated, run `ai-review --doctor` and read `docs/install.md` in this repo.
