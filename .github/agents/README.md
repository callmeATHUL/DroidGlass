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
- **ai-review** (on `pull_request`, or a PR comment containing `@agent`) — runs the `reviewer` + `security-auditor` roles through opencode and posts the result. Requires `OPENCODE_API_KEY`.
- **improve** (weekly, Mondays 06:00 UTC) — runs the `improver` role, and if it changes anything, opens a PR. Requires `OPENCODE_API_KEY`.

## Setup

Repository → Settings → Secrets and variables → Actions:

- **Secret `OPENCODE_API_KEY`** — provider key for opencode (mapped to `ANTHROPIC_API_KEY` in the workflow). Without it, `ai-review` and `improve` are skipped; `checks` still runs.
- **Variable `OPENCODE_MODEL`** (optional) — e.g. `anthropic/claude-sonnet-4-6`. Defaults to that value.

## Local use

```bash
bash .github/scripts/agent-checks.sh
```

Exits non-zero on hard failures and prints the markdown report used in CI.
