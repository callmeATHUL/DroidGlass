#!/usr/bin/env bash
# Deterministic checks run by the Agent workflow and locally.
# Prints a markdown report to stdout; exits non-zero if a hard check fails.
set -uo pipefail

fail=0
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

scripts() {
  git ls-files 'bin/*' '*.sh' 2>/dev/null | grep -vE '\.(md|png|qml|json)$'
}

echo "## Deterministic checks"
echo

echo "### Syntax (bash -n)"
while IFS= read -r f; do
  [ -n "$f" ] || continue
  if bash -n "$f" 2>"$tmp/bn"; then
    echo "- ✅ \`$f\`"
  else
    echo "- ❌ \`$f\`: $(tr '\n' ' ' <"$tmp/bn")"
    fail=1
  fi
done < <(scripts)

echo
echo "### Lint (shellcheck)"
if command -v shellcheck >/dev/null 2>&1; then
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    if shellcheck -S warning "$f" >"$tmp/sc" 2>&1; then
      echo "- ✅ \`$f\`"
    else
      echo "- ⚠️ \`$f\`:"
      sed 's/^/    /' "$tmp/sc"
    fi
  done < <(scripts)
else
  echo "- ⏭️ shellcheck not installed"
fi

echo
echo "### Security"
predictable=$(grep -rnE '/tmp/[^ "]*\$\(date' bin/ 2>/dev/null | grep -v 'mktemp' || true)
if [[ -n "$predictable" ]]; then
  echo "- ❌ date-based predictable temp path found:"
  echo "$predictable" | sed 's/^/    /'
  fail=1
else
  echo "- ✅ no date-based temp paths"
fi

fixedtmp=$(grep -rnE '>[[:space:]]*"?/tmp/[A-Za-z0-9._-]+' bin/ 2>/dev/null | grep -vE 'mktemp|\$' || true)
if [[ -n "$fixedtmp" ]]; then
  echo "- ❌ fixed /tmp redirection (use mktemp):"
  echo "$fixedtmp" | sed 's/^/    /'
  fail=1
else
  echo "- ✅ no fixed /tmp redirections"
fi

if grep -q 'mktemp' bin/droidglass 2>/dev/null; then
  echo "- ✅ \`mktemp\` used for screenshots"
else
  echo "- ❌ \`mktemp\` not used in bin/droidglass"
  fail=1
fi

secretlog=$(grep -rnE 'echo.*\$(.*(TOKEN|SECRET|PASSWORD|_KEY)|PHONE_NTFY_TOPIC)' bin/ 2>/dev/null || true)
if [[ -n "$secretlog" ]]; then
  echo "- ❌ possible secret logging:"
  echo "$secretlog" | sed 's/^/    /'
  fail=1
else
  echo "- ✅ no obvious secret logging"
fi

echo
if [[ $fail -eq 0 ]]; then
  echo "**Result: pass**"
else
  echo "**Result: fail**"
fi
exit "$fail"
