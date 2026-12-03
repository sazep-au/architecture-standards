#!/usr/bin/env bash
# Create the bot-team labels in a repo. Safe to run again: --force updates a label that exists.
# Usage: ./create-labels.sh <org>/<repo>
set -euo pipefail

repo="${1:?usage: create-labels.sh <org>/<repo>}"

# name|color|description
labels=(
  "requirement-review|1D76DB|Requirements change for PO review"
  "design-review|5319E7|Design PR waiting for BA review"
  "ba-approved|0E8A16|Approved by the Business Analyst; ready to merge"
  "design-defect|D93F0B|Design defect raised by the BA; design to fix"
  "amigos-ready|0E8A16|Feature requirements and design signed off; ready for the backlog groomer"
  "requirements-handoff|C5DEF5|BA hand-off of approved requirements to the Scrum Master (older route)"
  "sprint-planning|FBCA04|Code work for the Scrum Master to plan"
  "backlog|EDEDED|Groomed, not started"
  "ready|0E8A16|No open dependency or decision; a bot can pick it up"
  "development-review|1D76DB|Development PR ready for review"
  "ba-clarification|D876E3|Requirement gap found by development; BA to clarify"
  "architecture-review|5319E7|Found by architecture review"
  "backend|BFD4F2|Backend: services and BFF"
  "frontend|BFD4F2|Frontend: UI"
  "infra|BFD4F2|Infra: CDK, CI, deploy"
  "P0|B60205|Blocks other work or critical"
  "P1|D93F0B|Important"
  "P2|FBCA04|Nice to have"
  "feature|A2EEEF|New feature or request"
  "fix|D73A4A|Bug or defect fix"
  "security|B60205|Security vulnerability"
  "needs-approval|FBCA04|Bot request waiting for the owner's approval"
  "approved|0E8A16|Approved by the owner; the receiving bot may start"
)

for entry in "${labels[@]}"; do
  IFS='|' read -r name color description <<<"$entry"
  gh label create "$name" --repo "$repo" --color "$color" --description "$description" --force >/dev/null
  echo "ok  $name"
done
