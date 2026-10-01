# AGENTS.md — DroidGlass

Instructions for AI coding agents (Codex, Copilot, Claude, Cursor, etc.) working in this repository.

## Project

DroidGlass is a wireless Android control and screen-mirroring CLI for Omarchy (Arch + Hyprland). It talks to a phone over `adb` (USB, Wi-Fi :5555, or NetBird mesh) and drives a `scrcpy` mirror plus a small daemon.

## Layout

```
bin/droidglass          main CLI (bash, case dispatch)
bin/droidglassd         background daemon
plugins/                python plugins (bq-desktop-ai, ...)
hypr/                   Hyprland configs
.agents/skills/         project skills
.github/agents/         agent role definitions
.github/workflows/      CI + automated review
```

## Build / Run / Test

No build step. Everything is scripts.

```bash
bash -n bin/droidglass          # syntax check
shellcheck bin/droidglass      # lint (install via package manager)
bash bin/droidglass help       # smoke test CLI
bash bin/droidglass daemon status
```

There is no unit-test harness. Verify changes by running the affected subcommand and checking side effects, plus `bash -n` on every edited script.

## Code Style

- Bash: `set -euo pipefail` at the top of executables.
- Lowercase local variable names; quote every expansion.
- Prefer `[[ ]]` over `[ ]`, `$()` over backticks.
- Comment the *why* for security-sensitive blocks, not the *what*.
- Keep edits scoped. Do not reformat unrelated lines.

## Security Rules (enforced in review)

1. **No predictable temp paths.** Use `mktemp`; never `/tmp/name-$(date +%s)`.
2. **Validate before signaling.** Read `/proc/$pid/cmdline` and confirm it is our process *immediately* before `kill`, to avoid PID-reuse attacks.
3. **Never log secrets.** No device serials, tokens, `.env` contents, or `PHONE_*` values in output.
4. **Reject stale PID files** rather than signaling whatever now owns that PID.
5. **Quote untrusted input** (device paths, user args) before use.

## Pull Requests

- One logical change per PR.
- Reference the issue it closes.
- Explain *why*, not just what.
- Do not commit to `main` directly; branch first.
- Every PR is scanned by the `Agent Review` workflow (lint + security).

## For Agents

See `.github/agents/` for role definitions (reviewer, security-auditor, improver). When acting autonomously:

- Run the security checks before proposing a change.
- Do not merge, force-push, or rewrite history.
- Ask before anything destructive.
- Follow `.agents/skills/` for project-specific workflows.
