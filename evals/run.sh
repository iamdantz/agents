#!/usr/bin/env bash
# Compare the skills with a plain agent: evals/run.sh [options for `claude plugin eval`]
# The skills are manual, so the runs use a temporary copy in which the agent may pick them by itself.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
copy=$(mktemp -d)
trap 'rm -rf "$copy"' EXIT
cp -R "$root/.claude-plugin" "$root/skills" "$root/evals" "$copy/"
rm -rf "$copy/evals/results"
sed -i.bak '/^disable-model-invocation: true$/d' "$copy"/skills/*/SKILL.md
rm "$copy"/skills/*/SKILL.md.bak
claude plugin eval "$copy" --trust-plugin --scaffold --no-publish \
  --output-dir "$root/evals/results/$(date +%Y%m%d-%H%M%S)-$$" "$@" \
  --allow-tools Bash Write Edit
