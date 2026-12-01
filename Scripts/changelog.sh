#!/usr/bin/env bash
# Release notes for a tag, built from Conventional Commit subjects since the
# previous tag: `Scripts/changelog.sh v1.2.0 > notes.md`
set -euo pipefail

tag="${1:?usage: changelog.sh <tag>}"
previous="$(git describe --tags --abbrev=0 "${tag}^" 2>/dev/null || true)"
range="${previous:+${previous}..}${tag}"

section() {
  local title="$1" types="$2" lines
  lines="$(git log --no-merges --format='%s (%h)' "$range" \
    | grep -E "^(${types})(\([^)]*\))?!?: " \
    | sed -E 's/^[a-z]+(\(([^)]*)\))?!?: /- **\2** /; s/- \*\*\*\* /- /' || true)"
  if [[ -n "$lines" ]]; then
    printf '## %s\n\n%s\n\n' "$title" "$lines"
  fi
}

section "Features" "feat"
section "Fixes" "fix"
section "Performance" "perf"
section "Refactoring" "refactor"
section "Tests, Docs & Tooling" "test|docs|build|ci|chore|style"

if [[ -n "$previous" ]]; then
  printf '**Full changes:** `%s...%s`\n' "$previous" "$tag"
fi
