# ai-review

Fan-out de code/doc review para múltiplos agentes de IA via CLIs nativos, em paralelo, com um único comando.

```bash
ai-review -f docs/ARCHITECTURE.md -t architecture -l padrao
ai-review -f plan.md -t plan-review -l intenso
```

Opera em **dois níveis de serviço** principais (`-l` ou `-a`), ambos ancorados nos melhores modelos de fronteira de cada família:

- **`padrao` (`standard` / `default` / `balanced`)** → **Codex (`gpt-6.2-astra`) + Claude (`claude-opus-5-5`) + Antigravity (`gemini-4-carbon-high`)** com esforço `high` (substitui automaticamente `agy` por `gemini` em VMs Linux sem Antigravity).
- **`intenso` (`intense` / `full` / `all`)** → **Todos os provedores instalados** (**Codex + Claude + Antigravity + Gemini + Kimi + Cursor/Grok + Qwen**) com esforço máximo (`xhigh` / `max`).

## Por que

Uma segunda opinião pega o que o primeiro modelo perdeu. Várias segundas opiniões, de famílias de modelos realmente distintas (OpenAI, Anthropic, Google Gemini 4, Moonshot Kimi K3.1, xAI Grok 4.7, Alibaba Qwen4), pegam muito mais — e divergência entre elas mostra exatamente onde olhar com atenção.

## Quick start (2 minutos)

```bash
git clone https://github.com/pmdusso/ai-review ~/code/shared/ai-review
cd ~/code/shared/ai-review
./scripts/install.sh

# Diagnosticar CLIs instalados, modelos e autenticação
ai-review --doctor

# Validar sem chamar APIs
printf 'teste\n' | ai-review --dry-run -l padrao -s "Responda apenas OK."
```

Guia completo (VMs headless, auth, skills): [`docs/install.md`](docs/install.md).

## Casos de uso

| Cenário | Comando |
|---------|---------|
| Review padrão de PR diff | `git diff dev...HEAD \| ai-review -l padrao -t pr-review` |
| Review intenso de plano crítico | `ai-review -f plan.md -t plan-review -l intenso` |
| Review intenso de segurança | `ai-review -f app.py -t security -l intenso` |
| Pre-commit rápido | `git diff --cached \| ai-review -l fast --redact -s "Bugs óbvios."` |
| Diff + contexto do arquivo | `ai-review -f app.py -d -t pr-review` |
| Diagnosticar instalações/auth | `ai-review --doctor` |
| CI / headless com secrets | `ai-review --redact -l padrao -t pr-review -f app.py -o out.md` |

## Níveis de serviço

| Nível (`-l` / `-a`) | Agentes | Modelos & Esforço | Quando |
|---------------------|---------|-------------------|--------|
| `padrao` / `standard` (default) | `codex,claude,agy` | `gpt-6.2-astra` (`high`), `claude-opus-5-5` (`high`), `gemini-4-carbon-high` | PRs, specs e planos do dia a dia |
| `intenso` / `intense` / `full` | `codex,claude,agy,gemini,kimi,cursor,qwen` | Todos os modelos de fronteira em esforço máximo (`xhigh` / `max`) | Arquitetura crítica, planos grandes, auditoria de segurança |
| `fast` / `rapido` | `agy` (fallback automático) | `gemini-4-hydrogen-medium` / `gemini-3.8-flash` | Iteração rápida e pre-commit |

Aliases legados (`balanced` → `standard`, `default` → `standard`, `all` → `intense`, `default+claude` → `intense`) continuam funcionando.

## Templates

Templates bundled: `security`, `architecture`, `pr-review`, `plan-review` (ver [`templates/`](templates/)).

```bash
ai-review -f main.py -t security -l padrao
./scripts/install-templates.sh          # → ~/.config/ai-review/templates/
./scripts/install-templates.sh --project
```

Ordem de busca, catálogo completo de modelos e schema YAML: [`docs/reference.md`](docs/reference.md).

## Config por projeto

```bash
/path/to/ai-review/scripts/init-project.sh
```

Cria `.ai-review/config.yaml` e templates locais. Exemplo: [`templates/config.example.yaml`](templates/config.example.yaml).

Prioridade: **CLI > env `AI_REVIEW_*` > config do projeto > config global > defaults**.

## Integração com agentes de código

`./scripts/install.sh` instala o binário, os templates globais e as skills automaticamente (`--no-skills` para pular).

| Ecossistema | Arquivos | Instalação |
|---|---|---|
| Agents / Claude / Codex / Kimi (skill) | `SKILL.md` | via `install.sh` → `~/.agents/skills`, `~/.claude/skills`, `~/.codex/skills` |
| Gemini CLI (extension) | `gemini-extension.json`, `GEMINI.md`, `commands/ai-review.toml` | `gemini extensions link <repo>` |

Pre-commit em repos consumidores:

```bash
/path/to/ai-review/scripts/install-pre-commit.sh
```

## Segurança

O conteúdo é enviado a provedores externos. O script escaneia secrets e **aborta** se encontrar algo — em ambientes não interativos use `--redact` ou `--allow-secrets`. Detalhes: [`docs/reference.md`](docs/reference.md#secret-scan).

## Troubleshooting

| Problema | Solução |
|----------|---------|
| Checar status geral dos CLIs e logins | `ai-review --doctor` |
| Cursor pulado por falta de login | `cursor-agent login` (ou `CURSOR_API_KEY`) |
| Secret scan aborta em CI (exit 3) | `--redact` ou `--allow-secrets` |
| `yq` missing | `brew install yq` (só necessário com config YAML) |
| Timeout em revisões intensas | `--timeout 900` ou `AI_REVIEW_TIMEOUT_SECONDS=900` |

## Docs

- [`docs/reference.md`](docs/reference.md) — catálogo de modelos, níveis de serviço, flags, config YAML e secret scan
- [`docs/install.md`](docs/install.md) — instalação, auth em VMs headless, skills
- [`CONTRIBUTING.md`](CONTRIBUTING.md) — testes e contribuição
- [`CHANGELOG.md`](CHANGELOG.md) — histórico de versões

## Licença

[MIT](LICENSE)
