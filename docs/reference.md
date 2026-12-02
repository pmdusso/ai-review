# Referência técnica — ai-review

Fonte única de verdade para níveis de serviço, catálogo de modelos, flags, templates, config YAML e secret scan.

## Flags

| Flag | Descrição |
|------|-----------|
| `-f, --file <path>` | Arquivo a revisar |
| `-s, --system <text>` | Instrução de sistema / persona |
| `-p, --prompt <text>` | Prefixo de prompt (antes do conteúdo) |
| `-l, --level <tier>` | Nível de serviço: `standard` (`padrao`), `intense` (`intenso`), `fast` (`rapido`) |
| `-a, --agents <list>` | Preset/nível ou lista explícita de agentes separada por vírgula |
| `--allow-secrets` | Envia mesmo com secrets detectados |
| `--redact` | Substitui secrets por `[REDACTED]` e segue |
| `--dry-run` | Mostra nível, agentes, modelos, esforço e stats sem enviar |
| `--keep-results` | Mantém arquivos temp de stdout/stderr/status |
| `--list-agents` | Lista agentes, modelos, esforços e env overrides |
| `--doctor` | Diagnostica binários instalados, versões, modelos ativos e autenticação |
| `-o, --output <path>` | Salva relatório Markdown unificado |
| `-t, --template <name>` | Carrega system prompt de template |
| `-d, --diff` | Combina conteúdo do arquivo + `git diff` local |
| `--timeout <seconds>` | Timeout por agente (default: 600) |
| `--version` | Mostra versão do harness |
| `-h, --help` | Ajuda |

`-s` e `-t` são mutuamente exclusivos. `-l` e `-a` podem ser usados juntos (ex.: `-l intenso -a codex,claude` roda apenas Codex e Claude, mas com esforço de nível intenso).

## Níveis de serviço e presets

| Nível / Selector | Expande para | Esforço | Quando usar |
|------------------|--------------|---------|-------------|
| `standard` / `padrao` / `default` / `balanced` | `codex,claude,agy` | `high` | **Padrão do dia a dia:** tríade principal de fronteira (OpenAI + Anthropic + Google Gemini 4). Se `agy` não estiver instalado (ex.: VM Linux), substitui automaticamente por `gemini`. |
| `intense` / `intenso` / `full` / `all` / `default+claude` | `codex,claude,agy,gemini,kimi,cursor,qwen` | `xhigh` / `max` | **Revisão intensa:** dispara todos os ecossistemas instalados em paralelo na profundidade máxima. Provedores de preset sem login ativo (ex.: `cursor` antes de `cursor-agent login`) são pulados com aviso claro. |
| `fast` / `rapido` | `agy` (fallback: `gemini`, `qwen`, `codex`, `claude`) | `low` / modelo rápido | Checagem rápida e hooks de `pre-commit`. |

Lista explícita: `-a codex,claude,kimi` (aceita também os aliases `antigravity` → `agy` e `cursor-agent` → `cursor`).

## Catálogo de agentes e modelos (Dezembro/2026)

| Agente | CLI | Provedor / Família | Modelo default (`padrao` / `intenso`) | Alternativas disponíveis localmente | Env Override |
|--------|-----|--------------------|---------------------------------------|-------------------------------------|--------------|
| `codex` | `codex` | OpenAI (GPT-6.2) | `gpt-6.2-astra` (`effort=high` / `xhigh`) | `gpt-6.2-sol` (mais rápido), `gpt-6.1-terra`, `gpt-6.1-sol` | `AI_REVIEW_CODEX_MODEL` |
| `claude` | `claude` | Anthropic (Claude 5.5) | `claude-opus-5-5` (`effort=high` / `max`) | `claude-sonnet-5-5` (`sonnet`, mais veloz), `claude-fable-5` (`fable`, cota semanal restrita; possui fallback automático p/ `opus`) | `AI_REVIEW_CLAUDE_MODEL` |
| `agy` | `agy` | Google Antigravity (Gemini 4) | `gemini-4-carbon-high` (`fast`: `gemini-4-hydrogen-medium`) | `gemini-4-neon-xhigh`, `gemini-4-neon-high`, `gemini-4-argon-high`, `gemini-3.8-flash-high` | `AI_REVIEW_AGY_MODEL` |
| `gemini` | `gemini` | Google Gemini CLI (Gemini 3.x) | `gemini-3.1-pro-preview` (`fast`: `gemini-3.8-flash`) | `gemini-3.8-flash`, `gemini-3.5-flash-lite`, `auto` | `AI_REVIEW_GEMINI_MODEL` |
| `kimi` | `kimi` | Moonshot AI (Kimi K3.1) | `kimi-code/k3.1-pro` (2.8T MoE, 1M ctx) | `kimi-code/k3.1-pro-highspeed` (2x custo), `kimi-code/k3`, `kimi-code/kimi-for-coding` | `AI_REVIEW_KIMI_MODEL` |
| `cursor` | `cursor-agent` | Cursor (xAI Grok / Composer) | `grok-4.7-high` (`intenso`: `grok-4.7-xhigh`, `fast`: `composer-2.5-fast`) | `grok-4.7-xhigh-fast`, `composer-2.5`, `muse-spark-1.3-max`, `claude-opus-5-5-max` | `AI_REVIEW_CURSOR_MODEL` |
| `qwen` | `qwen` | Alibaba Token Plan (DashScope) | `qwen4-max` (2.4T MoE, 1M ctx) | `glm-5.3` (especialista em security/auditoria), `deepseek-v4-pro`, `qwen3.8-max`, `qwen3.6-flash` | `AI_REVIEW_QWEN_MODEL` |

### Notas técnicas sobre os runners

- **Isolamento de hooks e MCPs:** `codex` roda com `--ignore-user-config --ignore-rules --sandbox read-only --ephemeral`; `claude` e `qwen` rodam com `--safe-mode` em modo `plan`. Isso evita disparar hooks de sessão (`git-ai`, notificações) e economiza dezenas de milhares de tokens de MCPs/contextos globais a cada chamada.
- **Payloads grandes (>120 KB):** `agy`, `kimi` e `cursor` recebem prompts até 120 KB diretamente via flag e fazem fallback automático para arquivo em `$RESULTS_DIR` (`--add-dir`) quando o diff/arquivo é grande, evitando `E2BIG` (`ARG_MAX`).
- **Parsing limpo no Kimi:** `kimi` roda em `--output-format stream-json` e o `ai-review` extrai via `jq` apenas as mensagens finais do `assistant`, descartando banners de sessão e traces internos.

Outras variáveis de ambiente:

| Variável | Default | Uso |
|----------|---------|-----|
| `AI_REVIEW_LEVEL` | `standard` | Nível default (`standard`, `intense`, `fast`) |
| `AI_REVIEW_CODEX_EFFORT` | `high` (`standard`) / `xhigh` (`intense`) | `model_reasoning_effort` do Codex |
| `AI_REVIEW_CLAUDE_EFFORT` | `high` (`standard`) / `max` (`intense`) | `--effort` do Claude Code |
| `AI_REVIEW_TIMEOUT_SECONDS` | `600` | Timeout por agente em segundos |
| `AI_REVIEW_QWEN_AUTH_TYPE` | `openai` | `--auth-type` do Qwen Code |
| `AI_REVIEW_HOME` | dir do script | Raiz da instalação (templates bundled) |

## Templates (`-t`)

Ordem de busca do arquivo `<name>.txt`:

1. `./.ai-review/templates/<name>.txt` (projeto)
2. `~/.config/ai-review/templates/<name>.txt` (global do usuário)
3. `$AI_REVIEW_HOME/templates/<name>.txt` (instalação)
4. `<dir-do-script>/templates/<name>.txt` (bundled no repo)

Templates bundled: `security`, `architecture`, `pr-review`, `plan-review`.

## Config YAML

Prioridade (menor → maior):

1. Defaults do script
2. `~/.config/ai-review/config.yaml` (global)
3. `.ai-review/config.yaml` (projeto — sobe diretórios a partir do cwd ou do path de `-f`)
4. Env vars `AI_REVIEW_*`
5. Flags CLI (sempre ganham)

Requer [`yq`](https://github.com/mikefarah/yq) v4+ quando um arquivo de config existe.

Schema (`version: 1`):

```yaml
version: 1
level: standard           # standard (padrao) | intense (intenso) | fast (rapido)
# agents: [codex, claude, agy]
timeout_seconds: 600
template: pr-review       # default -t quando -s não foi passado
output: null              # default -o
redact: true              # default --redact
models:
  codex: gpt-6.2-astra
  claude: claude-opus-5-5
  agy: gemini-4-carbon-high
  gemini: gemini-3.1-pro-preview
  kimi: kimi-code/k3.1-pro
  cursor: grok-4.7
  qwen: qwen4-max
effort:
  codex: high
  claude: high
```

## Secret scan

Antes do envio, o script escaneia system instruction, prompt prefix e conteúdo por padrões comuns (API keys, private keys, tokens).

| Situação | Comportamento |
|----------|---------------|
| Nenhum match | Segue normalmente |
| Match + `--redact` | Substitui por `[REDACTED]` e segue |
| Match + `--allow-secrets` | Avisa e segue |
| Match + TTY interativo | Pergunta `[y/N]` |
| Match + sem TTY (CI) | Aborta com exit `3` |

## Dependências

| Dep | Quando |
|-----|--------|
| `bash` 3.2+ | Sempre |
| `jq` | Agente `kimi` (parsing `stream-json`) |
| `yq` v4+ | Quando existe `config.yaml` (global ou projeto) |
| CLIs dos agentes | Conforme nível / `-a` (valide com `ai-review --doctor`) |
