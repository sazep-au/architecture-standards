# Bot team kit

How to set up the same team of Kiro Crew bots for a new product repo. The first team ran on Chimbuk. This kit is that team with the product name taken out. The six role files come from the bots themselves (each wrote its own role card from its real work).

Status: DRAFT. Items marked **CONFIRM** in a role file are things the bot could not prove yet. The team has run for about a week, so some roles (Code Reviewer, QA Engineer) are less proven than the others.

Placeholders: `<product>` (short name, for example `acme`), `<Product>` (display name), `<org>/<repo>` (the GitHub repo), `<owner>` (the GitHub user who approves and merges).

## 1. The team

Six bots per product. Each has its own workspace, memory and brief.

| Bot name | Display name | Job in one line | Role file |
|---|---|---|---|
| `<product>` | `<Product> Software Engineer` | Builds issues as pull requests, one per issue. | [roles/software-engineer.md](roles/software-engineer.md) |
| `<product>-business-analyst` | `<Product> Business Analyst` | Owns requirements. Reviews designs. Answers developer questions. | [roles/business-analyst.md](roles/business-analyst.md) |
| `<product>-backlog-groomer` | `<Product> Backlog Groomer` | Breaks signed-off features into small issues. | [roles/backlog-groomer.md](roles/backlog-groomer.md) |
| `<product>-scrum-master` | `<Product> Scrum Master` | Plans sprints and keeps the board true. | [roles/scrum-master.md](roles/scrum-master.md) |
| `<product>-code-reviewer` | `<Product> Code Reviewer` | Reviews pull requests against the architecture standards. | [roles/code-reviewer.md](roles/code-reviewer.md) |
| `<product>-qa-engineer` | `<Product> QA Engineer` | Owns the test plan and tests. Gives the deploy verdict. | [roles/qa-engineer.md](roles/qa-engineer.md) |

People: the **product owner (PO)** decides requirements and open questions. The **owner** (`<owner>`) approves sprints and bot-to-bot requests, and merges every pull request. They can be the same person.

Related but outside the set: a UI/UX designer bot opens design pull requests (label `design-review`). An architect bot raises `architecture-review` issues. Add them if the product needs them.

## 2. How work flows

```
PO -> Business Analyst -> Backlog Groomer -> Scrum Master -> Software Engineer -> Code Reviewer -> owner merges
          ^  |                                                     |                  
          |  +-- design-review / ba-approved (design PRs)         +-- ba-clarification (gaps) back to the BA
          QA Engineer: test plan, tests, PASS/BLOCKED verdict before deploy
```

1. The PO gives the BA a feature. The BA writes `.kiro/specs/<feature>/requirements.md` and opens a pull request (label `requirement-review`, branch prefix `doc/`). The PO decides open questions. The BA records each decision in `.kiro/requirements/decisions-log.md`.
2. The designer opens a design pull request (label `design-review`). The BA reviews it, approves by comment, and adds `ba-approved`. A defect goes to an issue labelled `design-defect`.
3. When the requirements are merged and the design is `ba-approved`, the BA opens one issue labelled `amigos-ready`.
4. The Backlog Groomer splits it into small issues. Each gets `sprint-planning`, an area (`backend`, `frontend`, `infra`) and a priority (`P0` to `P2`), plus `Parent:` and `Depends on:` lines. It adds `ready` only when no dependency is open and no owner decision is missing.
5. The Scrum Master puts the `sprint-planning` issues on the project board, grouped into themed sprints (fields `Sprint`, `Status`). The owner approves each sprint before it starts, and the Scrum Master marks it active with its order on the board. A new sprint starts only after the last one is done, deployed and tested.
6. The Software Engineer reads the active sprint on the board and builds its `ready` issues in order, one pull request each, labelled `development-review`. It moves the card to `In Progress`.
7. The Code Reviewer reviews pull requests labelled `development-review` against `architecture-standards`. It approves a passing pull request and requests changes on a failing one. It never merges and changes no labels.
8. The QA Engineer keeps the test plan and tests. Its verdict is PASS or BLOCKED. PASS needs the latest run of every API suite green. It posts the verdict on the release pull request. The owner deploys.
9. The pipeline must be green. The owner merges. The issue closes and the card moves to `Done`. `main` is not protected, so the owner is the only gate.
10. If the engineer finds a gap in a requirement, it opens a separate issue labelled `ba-clarification`. The BA answers. The engineer never edits requirement files.

**Hand-offs between bots.** Bots cannot message each other's chats. They hand work over through GitHub: labels, issues, pull requests and the project board. For example, the engineer reads the active sprint from the board. Nothing starts a bot when a label is added. Bots check for work every 30 to 60 minutes on a schedule, or when you ask.

## 3. Labels

Create them with [scripts/create-labels.sh](scripts/create-labels.sh). Run it once per repo.

| Label | Set by | Meaning |
|---|---|---|
| `requirement-review` | BA | Requirements change for PO review. |
| `design-review` | designer | Design pull request waiting for BA review. |
| `ba-approved` | BA | Design approved by the BA. |
| `design-defect` | BA | Defect in a design. The designer fixes it. |
| `amigos-ready` | BA | Requirements and design signed off. Ready for the groomer. |
| `sprint-planning` | groomer | The sprint pool: code work for the Scrum Master to plan. |
| `backlog` | groomer | Groomed, not started. |
| `ready` | groomer | No open dependency or decision. A bot can pick it up. The groomer sets it together with `sprint-planning`. |
| `development-review` | engineer | Pull request ready for review. |
| `ba-clarification` | engineer | Requirement gap. The BA clarifies. |
| `architecture-review` | architect | Found by an architecture review. |
| `backend`, `frontend`, `infra` | groomer | Area. |
| `P0`, `P1`, `P2` | groomer | Priority. |
| `feature`, `fix`, `security` | any bot | Type. |
| `needs-approval`, `approved` | bot / owner | The cross-repo approval gate (see [common-rules.md](common-rules.md)). |

Spell `sprint-planning` exactly. A misspelled twin label once split the issues across two labels.

## 4. Set up a new product

Steps marked **you** need a person. A bot cannot do them.

1. **you** Pick `<product>`, `<Product>`, the repo and `<owner>`.
2. **you** Make sure the repo has: a pull request template, a pull request title check, CI on branches that bots use (`feat/`, `fix/`, `perf/`, `refactor/`) and a weekly security scan. Branch protection on `main` is your choice. The Chimbuk owner left it off, so the Code Reviewer's verdict is advice and the owner is the only gate. Turn protection on (pull request and one approval) if you want the review to block a merge.
3. Run the labels script:
   ```bash
   ./bot-team/scripts/create-labels.sh <org>/<repo>
   ```
4. **you** Make an org project board with fields `Status` (`Todo`, `In Progress`, `On hold`, `Done`), `Sprint` and `Priority`. Turn on the built-in workflow that sets Done when an issue closes.
5. **you** Make a GitHub token for the bots' `gh` with scopes `repo`, `read:org` and `project`. Do not put it in any repo.
6. **you** Create the six bots. In the dashboard: **Bots → + → New Bot**. Or in a terminal:
   ```bash
   kirocrew agent create --name <product> --display-name "<Product> Software Engineer"
   kirocrew agent create --name <product>-business-analyst --display-name "<Product> Business Analyst"
   kirocrew agent create --name <product>-backlog-groomer --display-name "<Product> Backlog Groomer"
   kirocrew agent create --name <product>-scrum-master --display-name "<Product> Scrum Master"
   kirocrew agent create --name <product>-code-reviewer --display-name "<Product> Code Reviewer"
   kirocrew agent create --name <product>-qa-engineer --display-name "<Product> QA Engineer"
   ```
7. Put the briefs in the product repo. Copy [common-rules.md](common-rules.md) and the `roles/` folder to `docs/bot-team/`, replace the placeholders, and open a pull request. Merge it. The briefs then live in GitHub, not on one laptop. **Why this matters:** a bot's role is not stored in its agent spec (the spec stays empty). It lives in the bot's notes and chat. These files are the only durable copy.
8. Start each bot with this message:
   > Read docs/bot-team/common-rules.md and docs/bot-team/roles/<role>.md in the repo, then start. Set up your weekly checks and tell me what you could not prove (the CONFIRM items).
9. Ask each bot, after its first weeks, to fix its own role file as a pull request. This settles the **CONFIRM** items.
10. **you** Run the acceptance check below.

## 5. Acceptance check

- [ ] Six bots exist and each answers in its own thread.
- [ ] The role files are merged into `docs/bot-team/` of the product repo.
- [ ] All labels in section 3 exist, and the board has the three fields.
- [ ] Closing an issue moves its card to Done.
- [ ] Dry run: the BA writes one small requirement. It reaches `amigos-ready`. The groomer makes issues, one marked `ready`. The Scrum Master plans a sprint and the owner approves it. The engineer opens a pull request. CI is green. The reviewer reviews it. The owner merges. The board shows Done.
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

## 7. Known gaps

- The Code Reviewer has done one review pass.
- The QA Engineer has written no tests yet. Its verdict may describe an older commit than the one that ships. It must check the commit.
- The designer and architect bots are outside this kit.
- The role files still carry some CONFIRM marks that only weeks of use will settle.

## 8. Do not put in this repo

This repo is public. Never add account IDs, project IDs, keys, tokens, customer data or internal URLs. Use placeholders. Each product repo holds its own private details.
