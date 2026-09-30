# DroidGlass — Agent Rules

## Project Overview
DroidGlass is a wireless Android control & screen mirroring tool for Omarchy (Arch + Hyprland).

## Architecture
- `bin/droidglass` — Main CLI (bash)
- `bin/droidglassd` — Background daemon
- `DroidGlassWidget.qml` — Qt Quick widget
- `hypr/` — Hyprland configs
- `plugins/` — Python plugins (e.g., bq-desktop-ai)

## Agent Behavior (Autonomous)

### PR Review
- Review every PR for security, correctness, style
- Check PID-reuse races in daemon/mirror stop functions
- Check predictable path usage in screenshot/save functions
- Verify adb command error handling

### Self-Improvement
- Run `shellcheck` on all bash scripts weekly
- Run `shfmt` to enforce consistent formatting
- Check for stale `.pid` file cleanup on exit

### Automation
- Auto-close PRs with "duplicate" or "wontfix" labels when stale
- Generate CHANGELOG from PR titles on merge
- Tag releases when `manifest.json` version bumps

## Security Rules
1. Never use predictable temp paths — always use `mktemp`
2. Always validate `/proc/$pid/cmdline` before signaling
3. Re-validate cmdline immediately before `kill` to close TOCTOU
4. Never log secrets, tokens, or device serial numbers

## Code Style
- Bash: `set -euo pipefail`, lowercase vars, double-quote all expansions
- QML: 2-space indent, no trailing whitespace
- Python: match existing plugin style

## Testing
- `daemon_status` / `daemon_stop` / `daemon_start` — smoke test
- `mirror_stop` when no mirror running — should not error
- `shot` without args — should generate unique path via `mktemp`
