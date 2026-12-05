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
  "sprint-planning|FBCA04|Code work for the Scrum Master to plan"
  "backlog|EDEDED|Groomed, not started"
  "ready|0E8A16|Groomed and unblocked. Not the same as in a sprint (see development and design)"
  "development-review|1D76DB|Development PR ready for review"
  "ba-clarification|D876E3|Requirement gap found by development; BA to clarify"
  "ba-changes-requested|D876E3|BA review needs design changes; designer to revisit (see the linked design-defect issue)"
  "design|C2E0C6|Design work: the UI/UX Designer picks it up"
  "development|C2E0C6|Code work in the active sprint: the Software Engineer picks it up"
  "tech-review|FBCA04|Awaiting Tech Lead guidance"
  "tech-review-completed|0E8A16|Tech Lead guidance posted"
  "qa-ready|1D76DB|Development PR is up; QA can start testing"
  "qa-passed|0E8A16|QA: every test that applies has passed"
  "qa-failed|B60205|QA: a test failed; a defect issue is open"
  "qa-deferred|FBCA04|QA: some tests can run only after a deploy"
  "qa-code-review|1D76DB|QA test pull request: ready for code review"
  "deployment|5319E7|Deploy a sprint to an environment. Assigned to the owner"
  "deployed|0E8A16|The owner has deployed. QA can run the deferred tests"
  "by:technical-writer|BFDADC|Opened by the Technical Writer bot"
  "documentation|0075CA|Documentation work: the Technical Writer picks it up"
  "content|F9D0C4|Copy work: the Content Writer picks it up"
  "by:content-writer|BFDADC|Opened by the Content Writer bot"
  "sprint-announcement|EDEDED|Sprint started or closed. Open means the sprint is active"
  "sprint-review|C5DEF5|Sprint review: each role comments once, the owner accepts"
  "by:software-engineer|BFDADC|Opened by the Software Engineer bot"
  "by:business-analyst|BFDADC|Opened by the Business Analyst bot"
  "by:backlog-groomer|BFDADC|Opened by the Backlog Groomer bot"
  "by:scrum-master|BFDADC|Opened by the Scrum Master bot"
  "by:tech-lead|BFDADC|Opened by the Tech Lead bot"
  "by:ui-ux-designer|BFDADC|Opened by the UI/UX Designer bot"
  "by:code-reviewer|BFDADC|Opened by the Code Reviewer bot"
  "by:qa-engineer|BFDADC|Opened by the QA Engineer bot"
  "review-passed|0E8A16|Passed architecture and coding standards review"
  "review-failed|B60205|Failed architecture and coding standards review"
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
