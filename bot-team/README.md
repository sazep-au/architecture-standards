# Bot team kit

How to set up the same team of Kiro Crew bots for a new product repo. The first team ran on Chimbuk. This kit is that team with the product name taken out. The six role files come from the bots themselves (each wrote its own role card from its real work).

Status: DRAFT. Items marked **CONFIRM** in a role file are things the bot could not prove yet. The team has run for about a week, so some roles (Code Reviewer, QA Engineer) are less proven than the others.

Placeholders: `<product>` (short name, for example `acme`), `<Product>` (display name), `<org>/<repo>` (the GitHub repo), `<owner>` (the GitHub user who approves and merges).

## 1. The team

Ten bots per product. Each has its own workspace, memory and brief.

| Bot name | Display name | Job in one line | Role file |
|---|---|---|---|
| `<product>-software-engineer` | `<Product> Software Engineer` | Builds `development` issues as pull requests, one per issue. | [roles/software-engineer.md](roles/software-engineer.md) |
| `<product>-business-analyst` | `<Product> Business Analyst` | Owns requirements. Reviews designs. Answers developer questions. | [roles/business-analyst.md](roles/business-analyst.md) |
| `<product>-backlog-groomer` | `<Product> Backlog Groomer` | Breaks signed-off features into small issues. | [roles/backlog-groomer.md](roles/backlog-groomer.md) |
| `<product>-scrum-master` | `<Product> Scrum Master` | Plans sprints, keeps the board true, hands issues to the builders. | [roles/scrum-master.md](roles/scrum-master.md) |
| `<product>-tech-lead` | `<Product> Tech Lead` | Gives technical guidance on each issue before it is built. | [roles/tech-lead.md](roles/tech-lead.md) |
| `<product>-ui-ux-designer` | `<Product> UI/UX Designer` | Designs the screens and opens design pull requests. | [roles/ui-ux-designer.md](roles/ui-ux-designer.md) |
| `<product>-code-reviewer` | `<Product> Code Reviewer` | Reviews pull requests against the architecture standards. | [roles/code-reviewer.md](roles/code-reviewer.md) |
| `<product>-qa-engineer` | `<Product> QA Engineer` | Owns the test plan and tests. Gives the PASS or BLOCKED verdict. | [roles/qa-engineer.md](roles/qa-engineer.md) |
| `<product>-technical-writer` | `<Product> Technical Writer` | Owns the guides and the help articles, and keeps them true. | [roles/technical-writer.md](roles/technical-writer.md) |
| `<product>-content-writer` | `<Product> Content Writer` | Owns the words people read: site copy, email templates, screen text, release announcements. | [roles/content-writer.md](roles/content-writer.md) |

Name every bot `<product>-<role>`, as in the table. The bot id cannot be changed later. Renaming a bot changes only the name it shows, not its id, its workspace or its memory. (Chimbuk's engineer has the older id `chimbuk` for this reason.)

People: the **product owner (PO)** decides requirements and open questions. The **owner** (`<owner>`) approves sprints and bot-to-bot requests, and merges every pull request. They can be the same person.

An architect bot also raised `architecture-review` issues on Chimbuk. A release manager bot (release plans and the deploy order) was added later. Neither has a role file yet. The Content Writer role file is a draft from the kit author: the Chimbuk Content Writer never wrote a card. Add one when the product needs the role, and ask the bot to write its own role card first (step 9 below).

## 2. How work flows

The full chain, with the label at every hand-off, is in **[handoffs.md](handoffs.md)**. In short:

1. The PO gives the BA a feature. The BA writes the requirements and the PO decides the open questions.
2. The designer opens a design pull request. The BA approves it (`ba-approved`) or asks for changes (`ba-changes-requested`).
3. The BA opens an issue labelled `amigos-ready` and `tech-review`.
4. The Backlog Groomer splits it into small issues (`sprint-planning`, `ready`; a test-only card also gets `qa-ready`, R15). The Tech Lead gives guidance and adds `tech-review-completed`.
5. The Scrum Master plans a sprint, the owner approves it, and the Scrum Master opens a `sprint-announcement`. It puts each issue of the sprint on `development` (code) or `design` (screens), in dependency order.
6. The Software Engineer builds it. The PR gets `development-review`. The issue gets `qa-ready`.
7. The Code Reviewer labels the PR `review-passed` or `review-failed`. The QA Engineer labels the issue `qa-passed`, `qa-failed` or `qa-deferred` (tests that need a deploy).
8. The pipeline must be green. The owner merges. The card moves to `Done`.
9. When the last development card of the sprint has merged, the Scrum Master opens a `deployment` issue assigned to the owner. The owner deploys and adds `deployed`. QA then settles the deferred cards (rule R16).
10. When the last issue of the sprint closes (the deployment issue is one of them), the Scrum Master opens a `sprint-review` issue. Each role comments once. The Scrum Master sums up. The owner replies `accepted`, and only then does the sprint close and the next one start (rule R13).
11. After a feature merges, the Technical Writer updates the guides and the help articles that it changes, and tests each step it documents. It finds the merged pull requests itself. A card that changes only documentation carries `documentation` (rule R15).

Bots cannot message each other, and nothing wakes a bot when a label is added. They check every hour. The Scrum Master also audits the labels every 20 minutes while a sprint is in progress. See `handoffs.md` for the rules that keep the chain from sticking.

## 3. Labels

Create them with [scripts/create-labels.sh](scripts/create-labels.sh). Run it once per repo. Who adds, reads and removes each label is in [handoffs.md](handoffs.md).

Spell `sprint-planning` exactly. A misspelled twin label once split the issues across two labels.

## 4. Set up a new product

Steps marked **you** need a person. A bot cannot do them.

1. **you** Pick `<product>`, `<Product>`, the repo and `<owner>`.
2. **you** Make sure the repo has: a pull request template, a pull request title check, CI on branches that bots use (`feat/`, `fix/`, `perf/`, `refactor/`) and a weekly security scan. Branch protection on `main` is your choice. The Chimbuk owner left it off, so the Code Reviewer's verdict is advice and the owner is the only gate. Turn protection on (pull request and one approval) if you want the review to block a merge.
3. Run the labels script:
   ```bash
   ./bot-team/scripts/create-labels.sh <org>/<repo>
   ```
4. **you** Make an org project board with fields `Status` (`Todo`, `In Progress`, `Review`, `On hold`, `Done`), `Sprint` and `Priority`. Turn on the built-in workflow that sets Done when an issue closes.
5. **you** Make a GitHub token for the bots' `gh` with scopes `repo`, `read:org` and `project`. Do not put it in any repo.
6. **you** Create the ten bots. In the dashboard: **Bots → + → New Bot**. Or in a terminal:
   ```bash
   kirocrew agent create --name <product>-software-engineer --display-name "<Product> Software Engineer"
   kirocrew agent create --name <product>-business-analyst --display-name "<Product> Business Analyst"
   kirocrew agent create --name <product>-backlog-groomer --display-name "<Product> Backlog Groomer"
   kirocrew agent create --name <product>-scrum-master --display-name "<Product> Scrum Master"
   kirocrew agent create --name <product>-code-reviewer --display-name "<Product> Code Reviewer"
   kirocrew agent create --name <product>-qa-engineer --display-name "<Product> QA Engineer"
   kirocrew agent create --name <product>-tech-lead --display-name "<Product> Tech Lead"
   kirocrew agent create --name <product>-ui-ux-designer --display-name "<Product> UI/UX Designer"
   kirocrew agent create --name <product>-technical-writer --display-name "<Product> Technical Writer"
   kirocrew agent create --name <product>-content-writer --display-name "<Product> Content Writer"
   ```
7. Put the briefs in the product repo. Copy [common-rules.md](common-rules.md), [handoffs.md](handoffs.md) and the `roles/` folder to `docs/bot-team/`, replace the placeholders, and open a pull request. Merge it. The briefs then live in GitHub, not on one laptop. **Why this matters:** a bot's role is not stored in its agent spec (the spec stays empty). It lives in the bot's notes and chat. These files are the only durable copy.
8. Start each bot with this message:
   > Read docs/bot-team/common-rules.md and docs/bot-team/roles/<role>.md in the repo, then start. Set up your weekly checks and tell me what you could not prove (the CONFIRM items).
9. Ask each bot, after its first weeks, to fix its own role file as a pull request. This settles the **CONFIRM** items.
10. **you** Run the acceptance check below.

## 5. Acceptance check

- [ ] Ten bots exist and each answers in its own thread.
- [ ] The role files are merged into `docs/bot-team/` of the product repo.
- [ ] All labels in section 3 exist, and the board has the three fields.
- [ ] Closing an issue moves its card to Done.
- [ ] Dry run: the BA writes one small requirement. It reaches `amigos-ready`. The groomer makes issues, one marked `ready`. The Tech Lead adds `tech-review-completed`. The Scrum Master plans a sprint, the owner approves it, and the Scrum Master hands the issue over with `development`. The engineer opens a pull request. CI is green. The reviewer reviews it. The owner merges. The board shows Done.
- [ ] A bot that finds a problem in another repo opens a `request:` issue there and waits for `approved`.

## 6. What changes per product

| Part | Same everywhere | Changes |
|---|---|---|
| Roles, labels, flow | Yes | |
| Common rules | Yes | Owner name. |
| Requirement file layout | Yes | |
| AWS accounts, regions, deploy steps | | Per product. Keep them out of this repo. |
| Build, test and lint commands | | Per stack (`pnpm`, `yarn`, `npm`). |
| Branch prefixes that run CI | | Per repo. Read its CI workflow. |
| Sign-in and identity provider | | Per product. May be out of scope for the BA. |

## 7. Open questions for the owner

Each has a default already written into the files. Change the file if you answer differently.

- **A. Tech review level.** The Tech Lead reviews the feature (on the `amigos-ready` issue) and each child task. Default: both levels (rule R3).
- **B. Designer merges.** The designer squash-merges its own `design/` pull request after `ba-approved` and green checks. The owner confirmed it, for design pull requests only (rule R9).
- **C. Architecture findings.** The architect adds `sprint-planning` to `architecture-review` issues so they get planned. Default: yes (rule R8).

Known weak spots: the Code Reviewer and the QA Engineer have little history. The Tech Lead wrote its own card after one day of work. The architect has no role file.

## 8. Do not put in this repo

This repo is public. Never add account IDs, project IDs, keys, tokens, customer data or internal URLs. Use placeholders. Each product repo holds its own private details.
