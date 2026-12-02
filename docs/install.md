# Instalação, autenticação e atualização

Este guia prepara uma máquina local (macOS) ou VM Linux para usar `ai-review` como comando global e autenticar os CLIs suportados.

## Instalação do `ai-review`

```bash
# Método recomendado (CLI + templates + skills):
./scripts/install.sh

# Sem symlinks de skills (só CLI + templates):
./scripts/install.sh --no-skills
```

Por padrão, `install.sh` cria:

| Destino | Aponta para |
|---------|-------------|
| `~/.local/bin/ai-review` | `~/code/shared/ai-review/ai-review` |
| `~/.agents/skills/ai-review` | checkout do repo |
| `~/.claude/skills/ai-review` | `~/.agents/skills/ai-review` |
| `~/.codex/skills/ai-review` | `~/.agents/skills/ai-review` |

Valide o ambiente completo com:

```bash
ai-review --version
ai-review --doctor
ai-review --list-agents
```

## Instalação dos CLIs de agentes

Use Node 22+ via `nvm` para os CLIs distribuídos via `npm`, e os instaladores oficiais para Claude Code, Antigravity, Cursor e Kimi Code:

```bash
nvm use 22
npm install -g \
  @openai/codex@latest \
  @google/gemini-cli@latest \
  @qwen-code/qwen-code@latest

brew install jq yq
```

CLIs standalone em `~/.local/bin` / `~/.kimi-code/bin`:

- **Claude Code (`claude`)**: instalador nativo Anthropic (`claude update` para atualizar)
- **Antigravity (`agy`)**: instalador Antigravity (`agy update` para atualizar)
- **Cursor Agent (`cursor-agent`)**: instalador Cursor CLI (`cursor-agent update` para atualizar)
- **Kimi Code (`kimi`)**: instalador Kimi Code em `~/.kimi-code/bin/kimi` (`kimi upgrade` para atualizar)

## Autenticação por provedor

Nunca commite chaves ou arquivos de sessão. Use `ai-review --doctor` para conferir o status de todos os agentes de uma vez.

| Agente | Autenticação interativa (macOS) | Autenticação headless (VM / CI) | Verificação |
| --- | --- | --- | --- |
| `codex` | `codex login` (ChatGPT Plus/Pro/Team) | `OPENAI_API_KEY` ou `codex login --device-auth` | `codex login status` |
| `claude` | `claude auth login` (Claude Max/Team) | `ANTHROPIC_API_KEY` | `claude auth status` |
| `agy` | Login integrado no Antigravity | Sessão Antigravity configurada | `agy models` |
| `gemini` | Login OAuth no `gemini` | `GEMINI_API_KEY` em `~/.gemini/.env` ou Vertex AI | `gemini --list-models` |
| `kimi` | `kimi login` (device-code flow) | `kimi login` (device-code funciona sem browser local) | `kimi doctor` |
| `cursor` | `cursor-agent login` | `CURSOR_API_KEY` ou `CURSOR_AUTH_TOKEN` | `cursor-agent about` |
| `qwen` | `~/.qwen/settings.json` (Token Plan / DashScope) | `OPENAI_API_KEY` + `OPENAI_BASE_URL` em `~/.qwen/.env` | `qwen --version` |

> **Atenção (`claude`):** Definir `ANTHROPIC_API_KEY` no ambiente tem precedência sobre assinatura Claude Pro/Max/Team e gera cobrança por API. Em máquina com assinatura logada, mantenha apenas `claude auth login`.

> **Atenção (`cursor` após migração de Mac):** A migração do macOS copia `~/.cursor/cli-config.json`, mas não transfere o token OAuth do Keychain. Rode `cursor-agent login` uma vez no terminal para reativar o `cursor` no nível `intenso`.

## Extensão Gemini CLI

Para usar `/ai-review` dentro do Gemini CLI:

```bash
gemini extensions link ~/code/shared/ai-review
```

## Validação pós-instalação

```bash
ai-review --doctor
printf '%s\n' "Teste pequeno" | ai-review --dry-run -l padrao -s "Responda apenas OK."
printf '%s\n' "Teste pequeno" | ai-review --dry-run -l intenso -s "Responda apenas OK."
printf '%s\n' "Teste pequeno" | ai-review -l padrao -s "Responda apenas OK."
```
