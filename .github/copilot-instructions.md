# GitHub Copilot Instructions — DroidGlass

Read `AGENTS.md` at the repository root first. It is the source of truth.

## Summary

- Bash CLI in `bin/`. No build step.
- Always run `bash -n <file>` and `shellcheck <file>` after editing a script.
- Security rules are mandatory: `mktemp` for temp files, validate `/proc/$pid/cmdline` immediately before `kill`, never log secrets.
- Keep changes scoped; do not reformat unrelated code.
- Do not commit to `main`; use a branch.
- Agent roles live in `.github/agents/` (reviewer, security-auditor, improver).

## When reviewing a PR

Apply the reviewer and security-auditor checklists in `.github/agents/`. Report findings as a single comment with a clear verdict.

## When implementing

Prefer the smallest correct change. Add tests only if a harness exists (currently: manual smoke run + `bash -n`).
