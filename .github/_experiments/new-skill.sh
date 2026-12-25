#!/usr/bin/env bash
# .github/_experiments/new-skill.sh
#
# EXPERIMENTAL — added 2026-12-13. Not promoted anywhere in public-facing
# docs (CONTRIBUTING.md, community/README.md). Do not link to this from
# contributor-facing text without a separate decision to do so.
#
# Objective: test whether a CLI scaffolding script lowers the barrier to
# submitting a community skill, as an alternative to GitHub's web editor
# (the currently promoted path — see .github/CONTRIBUTING.md). Adoption
# is unproven; this exists so the idea can be tried privately without
# committing to it. If it's ever promoted to contributors, that's a
# separate, later decision — not implied by this file's existence.
#
# Usage:
#   .github/_experiments/new-skill.sh <skill-name>            scaffold locally
#   .github/_experiments/new-skill.sh <skill-name> --submit   commit, push, open the PR
#
# Example:
#   .github/_experiments/new-skill.sh oss-vuln-remediation-highlight
#   # ... edit community/oss-vuln-remediation-highlight/README.md and skills/*.md ...
#   .github/_experiments/new-skill.sh oss-vuln-remediation-highlight --submit
#
# Requires the GitHub CLI (`gh`), authenticated.

set -euo pipefail

SKILL_NAME="${1:?Usage: $0 <skill-name> [--submit]}"
SUBMIT="${2:-}"
UPSTREAM="CAST-Extend/cast-ai"
SKILL_DIR="community/${SKILL_NAME}"
BRANCH="${SKILL_NAME}"

if [ "$SUBMIT" = "--submit" ]; then
  if [ ! -d "$SKILL_DIR" ]; then
    echo "No such folder: $SKILL_DIR — run without --submit first to scaffold it." >&2
    exit 1
  fi
  git add "$SKILL_DIR"
  git commit -m "Add ${SKILL_NAME} skill"
  git push -u origin "$BRANCH"
  gh pr create --repo "$UPSTREAM" --fill --head "$(gh api user --jq .login):${BRANCH}"
  exit 0
fi

# --- scaffold path ---

if ! gh repo view "$UPSTREAM" --json name >/dev/null 2>&1; then
  echo "gh CLI not authenticated or $UPSTREAM not reachable." >&2
  exit 1
fi

# Fork idempotently — no-ops if a fork already exists.
gh repo fork "$UPSTREAM" --clone=false --remote=false >/dev/null 2>&1 || true

if [ ! -d cast-ai ]; then
  gh repo clone "$(gh api user --jq .login)/cast-ai"
fi
cd cast-ai

git remote add upstream "https://github.com/${UPSTREAM}.git" 2>/dev/null || true
git fetch upstream
git checkout -b "$BRANCH" upstream/main

mkdir -p "$SKILL_DIR/skills"

cat > "$SKILL_DIR/README.md" <<EOF
# ${SKILL_NAME}

## Executive Summary
<!-- One paragraph: what problem this solves, how it works, who it's for. -->

## CAST Use Case
<!-- One of: Tech debt reduction | Risk reduction | Technology upgrades |
     App maintenance & enhancement | Modernization acceleration |
     Business rule extraction | Other -->

## Target Users
<!-- e.g. Application developer, Architect, Tech lead -->

## Benefits
<!-- Bullet list: what the user gains (accuracy, speed, effort reduction…) -->

## Status
<!-- One of: Demonstration only | Pilot-ready | Production-tested -->

## Version
<!-- Semantic version, e.g. 1.0.0 for an initial release -->

## Solution Description
<!-- How the skill works technically. -->

## Outputs Produced
<!-- What the user gets at the end. -->

## Workflow
<!-- Linear sequence. -->

## Pre-requisites
<!-- CAST products or capabilities required, MCP configuration, supported AI tools. -->

## Limitations
<!-- Known gaps. -->

## Package Contents
<!-- Table of files/folders and what each does. -->
EOF

cat > "$SKILL_DIR/skills/${SKILL_NAME}.md" <<EOF
<!-- Your skill's core prompt / workflow definition goes here. -->
EOF

echo "Scaffolded ${SKILL_DIR}/"
echo "Edit README.md and skills/${SKILL_NAME}.md, then re-run with --submit."
