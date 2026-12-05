# Hand-offs by label

The single map of how work moves between bots. Each role file follows it. If a role file and this file disagree, this file wins.

Status: DRAFT. Written from the live Chimbuk board on 4 Dec 2026, after the Tech Lead joined the team.

## How hand-offs work

- Bots cannot message each other. Work moves by **label** on an issue or pull request.
- The giver adds the label. The receiver removes it when it takes or finishes the work. A left-over label makes the next check pick the item up twice.
- All bots share one GitHub account. So assignees cannot route work, and a comment does not show which bot wrote it. **Every bot comment starts with its role in bold**, for example `**[Tech Lead]**`.
- Nothing wakes a bot when a label is added. Each bot checks every hour. The Scrum Master also audits the labels every 20 minutes while a sprint is in progress (an open `sprint-announcement`, R17). See "Check rhythm" in [common-rules.md](common-rules.md). A chain of six hand-offs takes up to six hours.
- The owner (`<owner>`) merges every pull request, with the exception in rule R9.

## The chain

```
PO -> BA ----------------------------------------------> amigos-ready + tech-review (issue)
                                                              |                |
                                                  Backlog Groomer          Tech Lead
                              children: sprint-planning + ready              tech-review-completed + guidance comment
                                                              |
                                                       Scrum Master  (needs ready + tech-review-completed)
                                                    development / design  (+ sprint-announcement open)
                                                       |                       |
                                          Software Engineer              UI/UX Designer
                                       PR: development-review          PR: design-review
                                       issue: qa-ready                       |
                                          |         |                       BA: ba-approved / ba-changes-requested
                                  Code Reviewer   QA Engineer
                              review-passed / failed   qa-passed / failed / deferred
                                          |
                                    owner merges
```

Side paths: the engineer opens `ba-clarification` for a requirement gap (the BA answers and closes it). The BA opens `design-defect` for a design defect (the designer fixes it). The architect opens `architecture-review` issues (see R8).

Sprint end: the Scrum Master opens `sprint-review`. Each role comments once. The Scrum Master sums up. The owner comments `accepted`. The Scrum Master then closes the review, the `sprint-announcement` and the milestone (R13).

## Label reference

| Label | On | Added by | Acted on by | Removed by |
|---|---|---|---|---|
| `requirement-review` | PR | BA | owner (merges) | ends with the merge |
| `design-review` | PR | designer | BA | ends with the merge |
| `ba-changes-requested` | design PR | BA | designer | BA, after the fixes are accepted |
| `design-defect` | issue | BA | designer | closes with the fix pull request |
| `ba-approved` | design PR | BA | designer | ends with the merge |
| `amigos-ready` | issue | BA (or owner) | backlog groomer | groomer, at hand-off |
| `tech-review` | issue | BA (with `amigos-ready`), Scrum Master, engineer, owner | Tech Lead | Tech Lead, when it adds `tech-review-completed` |
| `tech-review-completed` | issue | Tech Lead | engineer (start gate), Scrum Master (hand-off gate) | nobody |
| `sprint-planning` | issue | groomer (or designer or architect, see R8) | Scrum Master | Scrum Master, at hand-off |
| `ready` | issue | groomer (when it grooms, and again when the last dependency closes, R12) | Scrum Master (planning signal) | nobody |
| `development` | issue | Scrum Master (code-only cards, at hand-off); backlog groomer (code-and-test cards, at grooming, R15) | engineer | engineer, when its PR is up |
| `design` | issue | Scrum Master | designer | designer, when its PR is up |
| `sprint-announcement` | issue | Scrum Master | engineer, designer | Scrum Master closes the issue when the owner accepts the sprint review (R13) |
| `sprint-review` | issue | Scrum Master | every role bot (one comment each), then the owner | Scrum Master closes the issue after the owner accepts (R13) |
| `deployment` | issue | Scrum Master, when the sprint's last `development` card has merged (R16) | owner (deploys), engineer (deploy notes), QA (runs the deferred tests) | Scrum Master closes the issue after QA's summary |
| `deployed` | issue | the owner only, after the deploy (R16) | QA engineer | nobody |
| `documentation` | issue, PR | the technical writer on its own issues and pull requests; the groomer on a card that changes only documentation (R15); the owner, to ask for docs | technical writer | nobody |
| `content` | issue, PR | the content writer on its own issues and pull requests; the groomer on a card that changes only copy (R15); the owner, to ask for copy | content writer | nobody |
| `by:<role>` | issue, PR | the bot that opened it, on creation ("Who opened it" in common-rules.md) | everyone, to see who opened it | nobody |
| `development-review` | PR | engineer | code reviewer | nobody |
| `review-passed` | PR | code reviewer | owner | code reviewer, when a newer commit fails review |
| `review-failed` | PR | code reviewer | engineer (fixes it) | engineer, after it has pushed the fix and the pipeline is green, with a comment on what changed |
| `qa-ready` | issue | engineer (code-only card, when its PR is up, and again after a fix); backlog groomer (test-only and code-and-test cards, at grooming, R15) | QA engineer | QA engineer, when it sets a result label |
| `qa-passed` | issue | QA engineer | owner | QA engineer, if the issue is retested |
| `qa-failed` | issue | QA engineer | engineer (fixes, then adds `qa-ready`) | QA engineer, when it retests |
| `qa-deferred` | issue | QA engineer | QA engineer (after `deployed`, R16) | QA engineer, when it swaps in `qa-passed` or `qa-failed` |
| `qa-code-review` | PR | QA engineer (on its test pull request) | code reviewer | nobody |
| `ba-clarification` | issue | engineer (or tech lead) | BA | BA closes the issue |
| `architecture-review` | issue | architect | Scrum Master (via `sprint-planning`) | closes with the fix |
| `P0`, `P1`, `P2`, `backend`, `frontend`, `infra`, `feature`, `fix`, `security` | issue | groomer | all | nobody |

The old `requirements-handoff` label is retired. `amigos-ready` replaced it.

## Issue states

Labels and the sprint milestone answer these questions. No label is needed for the last one.

| Question | Answer | Label | Set by |
|---|---|---|---|
| Has the groomer finished, and does something still block it? | Groomed, still blocked | `sprint-planning`, no `ready` | groomer |
| Groomed, and nothing blocks it? | Eligible for a sprint | `sprint-planning` and `ready` | groomer |
| Is it in the sprint? | In the sprint | its milestone is the open `sprint-announcement`'s milestone | Scrum Master |
| Is it code, design, or tests? | Code only | `development` at hand-off, `qa-ready` when the PR is up | Scrum Master, engineer |
| | Design | `design` | Scrum Master |
| | Test only | `qa-ready`, no `development` | groomer (R15) |
| | Code and test | `development` and `qa-ready` | groomer (R15) |
| Can the builder start it now? | In the active sprint (milestone), every `Depends on` issue closed, and for the engineer `tech-review-completed` | none: the builder checks | builder |

`ready` stays on the issue after hand-off and after it closes. That is harmless.

## Rules that close the gaps

These came from a review of the live board. Each has the reason.

**R1. The start gate.** The Scrum Master puts the issues of the sprint it starts on `development` or `design`, in dependency order and priority order (`P0` first). It does not need `ready` for that (see R4). It adds `development` only to an issue that has `tech-review-completed`. If an issue has no tech label, it adds `tech-review` and waits. When it plans an upcoming sprint, it adds `tech-review` to every code card in that sprint that has neither tech label, so the guidance is ready before the sprint starts. Test-only cards, `deployment` issues and `sprint-review` issues need no tech review. The engineer starts only an issue that has `development` and `tech-review-completed`, in a sprint whose `sprint-announcement` is open, and whose `Depends on` issues are all closed. The card must also be in that sprint: its milestone is the milestone of the open `sprint-announcement` (R15). If the guidance says the issue is blocked on an owner decision, the engineer does not start it: it moves the card to On hold and comments why. On each check it reads new BA, Tech Lead and owner comments on On hold issues. When the answer lands, it adds `tech-review` so the Tech Lead refreshes the guidance, comments, moves the card back to Todo, and starts once the refreshed guidance is posted.
*Why:* 14 of the 17 `development` issues had neither tech label. The engineer skips them, and nobody was set to add the label, so they were stuck. A one-off pass by the Tech Lead on 4 Dec cleared them, but new issues arrive every day.

**R2. The Tech Lead works the label.** Each check, the Tech Lead takes every issue labelled `tech-review`. It adds `tech-review` itself only when the owner asks. It never reviews an issue that already has `tech-review-completed`, unless the issue changed. If `tech-review` is added to an issue that already has guidance and nothing has changed, the Tech Lead replies with a link to its guidance and removes `tech-review`.
*Why:* one label, one trigger, one owner (R11). On 4 Dec, three feature issues carried both labels after `tech-review` was added again.

**R3. Two levels of tech review.** The Tech Lead reviews at the feature level on the `amigos-ready` issue (approach, ADR needed or not, risks) and at the task level on each child issue (files, tests, standards). Task-level guidance may link to the feature-level comment. Each guidance comment has a `Level: feature` or `Level: task` line.
*Why:* this is what the Tech Lead does today, and its own role card confirms it. Open question A in the README asks the owner to confirm it.

**R4. Hand off the whole sprint; start in order.** The Scrum Master puts the whole sprint on `development` or `design`, in dependency order and priority order (`P0` first). An issue that waits on an earlier issue of the same sprint is handed off too. It stays in the sprint, and the engineer does not start it until every issue in its `Depends on` line is closed. The engineer checks that itself, because a label for it would lag by one check. The Scrum Master adds `development` only to code-only cards. Test-only and code-and-test cards already carry their labels from the groomer (R15).
*Why:* `ready` is the groomer's verdict: nothing blocks the issue when it is groomed. `development` means in the sprint. 13 open `development` issues had no `ready` because they wait on earlier issues of the sprint. That is a normal state, not an error.

**R5. The sprint gate.** The Scrum Master opens one issue labelled `sprint-announcement` when a sprint starts (title: `Sprint N started - <theme>`). It closes the issue when the owner accepts the sprint review (R13), not when the last issue closes. The engineer and designer take `development` and `design` cards only while an announcement is open.
*Why:* the label exists and bots use it, but no role file named it.

**R6. QA labels every verdict.** The QA engineer works issues labelled `qa-ready`, open or closed (a merged pull request closes its issue). QA tests a change only after its development pull request has merged. Until then QA posts one waiting comment, keeps `qa-ready`, and checks the pull request on each check. For each issue it has tested, it sets exactly one result label and removes `qa-ready`:

- `qa-passed`: every test that applies has passed.
- `qa-failed`: a test failed. QA opens a defect issue labelled `fix` and `sprint-planning`, linked to the original. When the engineer fixes it, the engineer adds `qa-ready` again, and QA removes `qa-failed` when it retests.
- `qa-deferred`: some tests can run only after a deploy. QA comments which tests, why, and in which environment they will run. It keeps `qa-deferred` until they have run.

Every verdict comment names the commit that was tested. Only one of the three result labels is on an issue at a time.

A `qa-deferred` card is settled through the sprint's `deployment` issue (R16).

Recommended: the owner does not promote a release to `prd` while any of its issues is `qa-failed` or `qa-deferred`. CONFIRM.

*Why:* a verdict inside a comment is hard to count and filter. Labels show the owner the test state on the board. `qa-deferred` is needed because some tests, such as post-deploy API tests, cannot run before a deploy.

**R7. The reviewer labels its verdict. The engineer clears a failure it has fixed.** On a pass, the code reviewer adds `review-passed`. On a fail it adds `review-failed`. GitHub refuses a formal approval or request-changes on a pull request opened from the same account (all bots share one), so the reviewer posts its verdict as a comment and sets the label. It reviews pull requests labelled `development-review` and the QA engineer's test pull requests labelled `qa-code-review`. When a newer commit fails review, the reviewer removes `review-passed`. The reviewer never removes `review-failed`. The engineer removes it, after it has pushed the fix on the same branch and the pipeline is green, and comments on what changed. The reviewer then reviews the new commit. If the reviewer passes a commit while `review-failed` is still on, it says so in a comment and the engineer removes the label. The reviewer changes no other label. The reviewer also watches the pull requests it has marked `review-failed`: each check, it re-reviews any such pull request that has a commit newer than its last review, whether or not the engineer has removed the label yet.
*Why:* the labels exist, but the reviewer role file said "no labels". Only two pull requests carry them, while nine pull requests with `development-review` were merged. The owner can see at a glance which merged PRs had a review. The engineer clears `review-failed` because it is the one who knows the fix is done (the engineer's own card said so; the first version of this file had the reviewer clear it, which clashed).

**R8. Architecture findings get planned.** The architect adds `sprint-planning` to every `architecture-review` issue, so the Scrum Master plans it. The groomer adds `ready` and a priority when no decision is open.
*Why:* 3 of the 4 open `architecture-review` issues had `ready` but no `sprint-planning`, so nobody would ever plan them.

**R9. The designer merges design pull requests (owner confirmed).** The designer squash-merges its own `design/` pull request once `ba-approved` is on, checks are green, and `ba-changes-requested` is off. This is an exception to "a bot never merges". The owner confirmed it in a direct instruction to the designer, for design pull requests only.

**R10. Answered means closed.** The BA closes a `ba-clarification` issue when its answer is on the issue and any spec change is merged.
*Why:* 18 were open and none had ever been closed, the oldest for over a day.

**R11. One owner per label.** Only the "Added by" bot adds a label, and only the "Removed by" bot removes it. A bot that finds a label wrong comments on the issue and tells the owner. It does not fix another bot's label. Two labels have a second adder for a stated case: `development` and `qa-ready` (R15).

**R12. `ready` follows the dependencies.** Each check, the Backlog Groomer looks at the `sprint-planning` issues that lack `ready`. When every issue in an issue's `Depends on` line is closed and no owner decision is open, it adds `ready`.
A `sprint-planning` issue opened by the designer or the architect (a `Plan fix` issue, for example) carries a `Depends on:` line, `none` if nothing blocks it. If it has none, the groomer comments asking the opener to add one, and does not add `ready` until the line exists. Four such issues had no line, so R12 skipped them.
*Why:* `ready` tells everyone which groomed issues nothing blocks. Four issues were unblocked when their dependency merged, and none got `ready`, because the groomer's rule covered `ready` only at the time of grooming.

**R13. The sprint review.** When the last open issue of the active sprint closes (the `deployment` issue is one of them, R16), or the owner moves the rest out, the Scrum Master opens one issue labelled `sprint-review`. Title: `Sprint N review - <theme>`. Milestone: the sprint's milestone. The body lists what was planned, done, moved out and still open, with the pull request for each done issue.

The `sprint-announcement` stays open during the review, so the Scrum Master keeps its 20-minute audit. Each role bot that sees an open `sprint-review` issue on its hourly check posts **one** comment on it, starting with its role in bold. It answers only for its own role:

| Role | Its comment covers |
|---|---|
| Software Engineer | what shipped, what was hard, any follow-up issue it opened |
| QA Engineer | `qa-passed`, `qa-failed` and `qa-deferred` counts for the sprint's issues, and which deferred tests still need a deploy |
| Code Reviewer | how many pull requests passed and failed review, and the most common reason for a fail |
| Tech Lead | tech debt or standards gaps found, and any ADR now needed |
| UI/UX Designer | design gaps found during the build, and any `design-defect` still open |
| Business Analyst | requirement gaps (`ba-clarification`) raised in the sprint, and which are still open |
| Backlog Groomer | how many `sprint-planning` issues are `ready` for the next planned sprint |
| Technical Writer | the documentation that shipped in the sprint, the pages now out of date, and the articles added |
| Content Writer | the copy that shipped in the sprint, and the text now out of date |

A role with nothing to report still comments: `Nothing to report.` If a role has not commented after one hour, the Scrum Master notes it in the summary and goes on.

The Scrum Master then posts one summary comment:
- Outcome: issues done out of planned, and what moved out.
- Deployed and tested: the release tags and the post-deploy test results (from QA's comment).
- Went well, and to fix: one short list each, taken from the role comments.
- Next: the proposed next sprint and its open owner decisions.

The owner replies `accepted` (and names the next sprint, or says to wait). Only an owner comment counts (see "Comments" in [common-rules.md](common-rules.md)): a comment by `<owner>` that does not start with a role tag. On `accepted`, the Scrum Master closes the review issue, closes the `sprint-announcement` issue (R5) and the sprint milestone, and posts a project status update in its hourly check. The next sprint starts only with the owner's approval.

*Why:* the bots cannot meet. A review issue with one comment per role gives every role a voice, keeps the record in one place, and turns the owner's acceptance into the sprint gate (done, deployed and tested, and the owner says yes). Draft by the Scrum Master.

**R17. The card audit.** While a sprint is in progress, the Scrum Master audits every card of the sprint every 20 minutes, so the next bot can pick each card up at its next hourly check. A card belongs to the sprint when its milestone is the milestone of the open `sprint-announcement`. The audit reads labels with REST only. It looks for these problems:

| # | Problem | Whose label | What the Scrum Master does |
|---|---|---|---|
| 1 | An open card with none of `development`, `design`, `documentation`, `content`, `qa-ready` or a `qa-` result label, so nobody has been handed it | Scrum Master | Adds `development` or `design`, in order (R1, R4). If the kind of work is unclear, comments |
| 2 | A `development` or `design` card with neither `tech-review` nor `tech-review-completed` | Scrum Master | Adds `tech-review` (R1) |
| 3 | A handed-off card that still has `sprint-planning` | Scrum Master | Removes `sprint-planning` |
| 4 | A card with `development` whose open pull request is up | Engineer | Comments on the card |
| 5 | An open pull request that closes a sprint card, without `development-review` (or `qa-code-review` for a QA pull request). A documentation or copy pull request (label `documentation` or `content`) is exempt: the owner reviews it | The bot that opened it (`by:` label) | Comments on the pull request |
| 6 | A test-only card with `development`, or a code-and-test card missing `development` or `qa-ready` (R15) | Backlog Groomer | Comments on the card |
| 7 | A card with both `tech-review` and `tech-review-completed` | Tech Lead | Comments on the card |
| 8 | A card without an area or a priority label | Backlog Groomer | Comments on the card |

The Scrum Master fixes only the labels it owns: it adds `development`, `design` and `tech-review`, and removes `sprint-planning` (R11). For any other label it comments on the card, starts the comment with its role, names the role that owns the fix, and does not touch the label. It comments once per card per problem, and never repeats. If the same problem is still there after two hourly checks, it tells the owner in one line. A clean audit ends with no message.

*Why:* every bot except the Scrum Master now checks once an hour. A missing or wrong label would cost the next bot a whole hour, and nobody would notice it. The audit makes sure each card is labelled for the next bot before that bot looks.

**R14. A standard beats guidance.** Tech Lead guidance, a task or a spec never overrides a standard in `<org>/architecture-standards`. If one asks for something a standard bans, the engineer follows the standard, comments why on the issue, and adds `tech-review` so the Tech Lead corrects its guidance. The Tech Lead reads the stack's testing standard before it writes the Tests part of its guidance.
*Why:* the standards ban property-based and fuzz tests (`api-development/api-typescript-standards.md` and `api-development/api-integration-testing-standards.md`). Some guidance and some spec tasks still asked for them, and both the engineer and QA had to work around it.

**R15. Test-only cards.** The Backlog Groomer decides the kind of work of each card when it grooms it, and sets the labels in the same pass as `sprint-planning`, area and priority:

| Kind of card | What it changes | Labels the groomer adds |
|---|---|---|
| Code only | Product code and its unit tests | No work-type label. The Scrum Master adds `development` at hand-off. The engineer adds `qa-ready` when its pull request is up. |
| Test only | Only the QA-owned suites (`tests/*-api`, end-to-end). No product code. | `qa-ready`. **No** `development`. |
| Code and test | Product code, and QA-owned suites | `development` and `qa-ready`. |
| Docs only | Only documentation: guides, help articles, the README. No code and no test. | `documentation`. **No** `development`. The Technical Writer takes it. |
| Copy only | Only words: site copy, email templates, screen text in message files. No logic and no test. | `content`. **No** `development`. The Content Writer takes it. |

A docs-only card about a feature depends on the feature's code card (`Depends on`), because the writer documents what has merged ("Boundaries" in the technical writer's role file).

A label set early must not start work early. So both bots check the sprint before they start a card:
- **In the active sprint:** the card's milestone is the milestone of the open `sprint-announcement`.
- **Dependencies:** every issue in its `Depends on` line is closed.
- The engineer also needs `tech-review-completed` (R1).

How QA starts a card that has `qa-ready`:
- A card that already has a development pull request is tested after that pull request has merged (R6), whatever its sprint.
- **Test only** (no `development` label and no development pull request that closes the card): the card is the testing task. QA writes the tests on the card itself, with no sub-issue. Its pull request closes the card and carries `qa-code-review`. QA then sets one result label and removes `qa-ready` (R6).
- **Code and test** (it still has `development`, or its development pull request is not merged): QA waits. It posts one waiting comment, keeps `qa-ready`, and tests after the merge (R6).

The engineer never starts a card without `development`, so it never picks up a test-only card. It never edits the QA-owned suites.

*Why:* test cards, such as updates to an API test suite, sat in `sprint-planning` with no way to reach QA. A test card that carried `development` was skipped by the engineer and left for QA to pick up. The groomer knows the kind of work when it writes the card.

**R16. Deferred tests and the deployment issue.** Some tests can run only after a deploy. QA labels those cards `qa-deferred` (R6). The owner does the deploy, so the deploy gets its own card, assigned to the owner.

1. **Open it.** When the last `development` card of a sprint has merged (no open card of the sprint still carries `development`), the Scrum Master opens one issue. Title: `Sprint N deploy to <env> - <theme>`. Label: `deployment`. Milestone: the sprint's. Assignee: the owner. The body lists the sprint's merged pull requests, the `qa-deferred` cards that wait on this deploy, and the post-deploy test workflows that will run. The Scrum Master tells the owner in one line in its chat. If nothing in the sprint needs a deploy, it says `No deploy needed` on the `sprint-announcement` and opens none. The owner may ask for the issue earlier. A later deploy of the same sprint gets a new issue.
2. **Deploy notes.** The Software Engineer posts one comment on it within one hour: the deploy order (from `docs/deployment-guide.md`) and any manual step or risk: a data reset, secrets to set, a known bug that is not in the release. Never a secret-looking value.
3. **Deploy.** The owner deploys, then adds the label `deployed` to the issue. Only the owner adds `deployed`. All bots share the owner's account, so a label from the owner and from a bot look the same. A bot never adds it (R11), and QA checks the deploy itself (next step), so a wrong label cannot produce a false pass.
4. **QA runs the deferred cards.** When a `deployment` issue has `deployed`, QA takes each `qa-deferred` card whose merge commit is in the deployed commit. The deployed commit is the `head_sha` of the post-deploy test run. QA checks it with REST: `gh api repos/<org>/<repo>/compare/<merge-commit>...<head_sha> --jq .status` says `ahead` or `identical`. The post-deploy API test workflows (`04-...-test-*-api`) start by themselves after a deploy, so QA reads their results. For each card QA sets `qa-passed` or `qa-failed` and removes `qa-deferred`, and its comment names the deployed commit and the run (R6). A failed card gets a defect issue (R6). A card whose merge is not in the deployed commit stays `qa-deferred`, with one comment saying so. If `deployed` is on and no post-deploy run exists, QA says so on the deployment issue and asks the owner to start the test workflow. QA never starts a deploy or destroy workflow.
5. **Summary and close.** QA posts one summary comment on the deployment issue: how many cards passed, failed and are still deferred, with the run links. The Scrum Master then closes the deployment issue.
6. **The sprint review.** The deployment issue has the sprint's milestone, so it counts as an open issue of the sprint. R13 starts only after it is closed. The review's "Deployed and tested" part comes from QA's summary.
7. **Release notes.** When the Scrum Master has closed the deployment issue, the Technical Writer (if the project has one) writes the release notes from the pull requests the issue lists. It opens them as a documentation pull request with `Refs #<deployment issue>`. The sprint review does not wait for them.

*Why:* seven `qa-deferred` cards waited on a deploy with nothing to say when it had happened, and the owner had no card to find the deploy work. The deployment issue is the card. The `deployed` label is the signal. QA's commit check is the safety.

*Environments:* the title names the environment. `dev` first. A deploy to `prd` follows the same steps, and QA reads its smoke tests.
