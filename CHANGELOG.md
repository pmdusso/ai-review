# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.3.0] - 2026-12-01

### Added

- Two service levels via `-l, --level` (or `-a`):
  - `standard` (`padrao` / `balanced` / `default`): core frontier triad (`codex`, `claude`, `agy`) with `high` reasoning effort and automatic fallback from `agy` to `gemini` on headless VMs
  - `intense` (`intenso` / `full` / `all`): full multi-provider fan-out (`codex`, `claude`, `agy`, `gemini`, `kimi`, `cursor`, `qwen`) at `xhigh`/`max` effort
- Native CLI integrations for Antigravity (`agy` / `antigravity`), Kimi Code (`kimi` via `stream-json`), and Cursor Agent (`cursor` / `cursor-agent`)
- `--doctor` health-check command reporting binary path, version, active model, and authentication readiness for every supported CLI
- Automatic PATH discovery (`ensure_cli_paths`) across `~/.local/bin`, `~/.kimi-code/bin`, `~/.antigravity/antigravity/bin`, Homebrew, and NVM Node installations
- Isolation flags (`--ignore-user-config --ignore-rules` on Codex, `--safe-mode` on Claude and Qwen) to prevent hook side effects and MCP/context token bloat during read-only reviews
- Automatic fallback to `claude-opus-5-5` if `claude` is configured with `fable` and hits its weekly quota limit

### Changed

- Updated default frontier models:
  - `codex`: `gpt-5.5` → `gpt-6.2-astra`
  - `claude`: `claude-fable-5` (opt-in) → `claude-opus-5-5` (included in `standard` and `intense`)
  - `agy`: `gemini-4-carbon-high` (`gemini-4-hydrogen-medium` in `fast`)
  - `gemini`: `gemini-3.1-pro-preview` (`gemini-3.8-flash` in `fast`)
  - `kimi`: `kimi-code/k3.1-pro`
  - `cursor`: `grok-4.7-high` (`grok-4.7-xhigh` in `intense`, `composer-2.5-fast` in `fast`)
  - `qwen`: `qwen3-coder-plus` → `qwen4-max`
- Soft presets now gracefully skip unauthenticated preset agents (such as `cursor-agent` before login) with an actionable hint instead of failing the run

### Removed

- Retired `auggie` (Augment CLI) and `mmx` (MiniMax CLI) integrations

## [0.2.0] - 2026-07-15

### Added

- Bundled templates: `security`, `architecture`, `pr-review`, `plan-review`
- Agent presets: `fast`, `balanced`, `full`
- Project/global YAML config via `.ai-review/config.yaml` (requires `yq` v4+)
- `--version` and `VERSION` file
- `scripts/install.sh` (CLI + templates + skill symlinks; `--no-skills` to skip), `scripts/install-templates.sh`, `scripts/init-project.sh`
- `docs/reference.md` as single technical reference
- bats test suite with mock CLIs, shellcheck CI, Makefile
- `CONTRIBUTING.md`

### Changed

- Template lookup now falls back to `$AI_REVIEW_HOME/templates` and script-dir templates
- Pre-commit installer uses `ai-review` from PATH, `--redact`, and `fast` preset
- README restructured for team onboarding

### Removed

- Duplicate `ai-review.md` workflow doc (use `SKILL.md`)
- Incomplete GitHub PR-review workflow skeleton (replaced by quality CI)

## [0.1.0] - 2026-04-06

### Added

- Initial multi-agent fan-out harness via native CLIs
- Secret scan, `--redact`, `--dry-run`, `-o`, `-t`, `-d`
- Codex/Claude skill and Gemini extension packaging
