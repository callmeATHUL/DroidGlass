# DroidGlass Agents

Autonomous review and improvement for this repository, run by GitHub Actions.

## Roles

| File | Role |
|------|------|
| `reviewer.md` | Reviews PRs for correctness, scope, style |
| `security-auditor.md` | Finds PID-reuse, temp-path, injection, secret-leak defects |
| `improver.md` | Proposes one small safe improvement per run |

Project-wide rules live in `/AGENTS.md`.

## Workflows

`.github/workflows/agent.yml`

- **checks** (on `pull_request`) — runs `.github/scripts/agent-checks.sh`: `bash -n`, `shellcheck`, and security greps. Always runs; posts a report and fails the job on hard failures. No secrets needed.
- **secrets** (on `pull_request`) — runs `gitleaks` against `.gitleaks.toml` on the PR diff. Fails on any bank/internal/secret pattern. No secrets needed.
- **ai-review** (on `pull_request`, or a PR comment containing `@agent`) — runs the `reviewer` + `security-auditor` roles through opencode, in a **matrix** (one comment per model). The diff is redacted before it leaves CI.
- **improve** (weekly, Mondays 06:00 UTC) — runs the `improver` role, and if it changes anything, opens a PR.

## Model / auth

`ai-review` runs a matrix — each model posts its own tagged comment:

| Label | Model | Auth |
|-------|-------|------|
| `deepseek` | `deepseek/deepseek-flash` | secret `DEEPSEEK_API_KEY` |
| `openrouter-qwen` | `openrouter/qwen/qwen3.8-27b:free` | secret `OPENROUTER_API_KEY` (free model) |
| `openrouter-nemotron` | `openrouter/nvidia/nemotron-3-super-120b-a12b:free` | secret `OPENROUTER_API_KEY` (free model) |

A matrix entry whose key is absent is skipped (no failure). Set these as repo or
org **Actions secrets**:

- `DEEPSEEK_API_KEY`
- `OPENROUTER_API_KEY`

Optional:

- **Variable `OPENCODE_MODEL`** — model for the weekly `improve` job (default `deepseek/deepseek-flash`).

A redaction step (`sed`) strips `soharinternational*` and `10.153.x` from the
diff before any prompt is sent to a provider.

## Local use

```bash
bash .github/scripts/agent-checks.sh                 # deterministic checks
gitleaks detect --source . --config .gitleaks.toml --redact --no-git
```

Both exit non-zero on findings.
