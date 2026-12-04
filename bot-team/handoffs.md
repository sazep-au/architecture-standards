# Hand-offs by label

The single map of how work moves between bots. Each role file follows it. If a role file and this file disagree, this file wins.

Status: DRAFT. Written from the live Chimbuk board on 4 Dec 2026, after the Tech Lead joined the team.

## How hand-offs work

- Bots cannot message each other. Work moves by **label** on an issue or pull request.
- The giver adds the label. The receiver removes it when it takes or finishes the work. A left-over label makes the next check pick the item up twice.
- All bots share one GitHub account. So assignees cannot route work, and a comment does not show which bot wrote it. **Every bot comment starts with its role in bold**, for example `**[Tech Lead]**`.
- Nothing wakes a bot when a label is added. Each bot checks on a schedule: every 10 minutes while a sprint is in progress (an open `sprint-announcement`), every hour otherwise. See "Check rhythm" in [common-rules.md](common-rules.md). A chain of six hand-offs takes up to an hour in a sprint, and up to six hours outside one.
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
| `development` | issue | Scrum Master | engineer | engineer, when its PR is up |
| `design` | issue | Scrum Master | designer | designer, when its PR is up |
| `sprint-announcement` | issue | Scrum Master | engineer, designer | Scrum Master closes the issue when the sprint ends |
| `development-review` | PR | engineer | code reviewer | nobody |
| `review-passed` | PR | code reviewer | owner | code reviewer, when a newer commit fails review |
| `review-failed` | PR | code reviewer | engineer (fixes it) | engineer, after it has pushed the fix and the pipeline is green, with a comment on what changed |
| `qa-ready` | issue | engineer (again after a fix) | QA engineer | QA engineer, when it sets a result label |
| `qa-passed` | issue | QA engineer | owner | QA engineer, if the issue is retested |
| `qa-failed` | issue | QA engineer | engineer (fixes, then adds `qa-ready`) | QA engineer, when it retests |
| `qa-deferred` | issue | QA engineer | QA engineer (after the deploy) | QA engineer, when it swaps in `qa-passed` or `qa-failed` |
| `qa-code-review` | PR | QA engineer (on its test pull request) | code reviewer | nobody |
| `ba-clarification` | issue | engineer (or tech lead) | BA | BA closes the issue |
| `architecture-review` | issue | architect | Scrum Master (via `sprint-planning`) | closes with the fix |
| `P0`, `P1`, `P2`, `backend`, `frontend`, `infra`, `feature`, `fix`, `security` | issue | groomer | all | nobody |

The old `requirements-handoff` label is retired. `amigos-ready` replaced it.

## Issue states

Three labels answer three different questions. No label is needed for the fourth.

| Question | Answer | Label | Set by |
|---|---|---|---|
| Has the groomer finished, and does something still block it? | Groomed, still blocked | `sprint-planning`, no `ready` | groomer |
| Groomed, and nothing blocks it? | Eligible for a sprint | `sprint-planning` and `ready` | groomer |
| Is it in the sprint? | In the sprint | `development` or `design` | Scrum Master |
| Can the builder start it now? | In the sprint, every `Depends on` issue closed, `tech-review-completed` | none: the builder checks | builder |

`ready` stays on the issue after hand-off and after it closes. That is harmless.

## Rules that close the gaps

These came from a review of the live board. Each has the reason.

**R1. The start gate.** The Scrum Master puts the issues of the sprint it starts on `development` or `design`, in dependency order and priority order (`P0` first). It does not need `ready` for that (see R4). It adds `development` only to an issue that has `tech-review-completed`. If an issue has no tech label, it adds `tech-review` and waits. When it plans an upcoming sprint, it adds `tech-review` to every issue in that sprint that has neither tech label, so the guidance is ready before the sprint starts. The engineer starts only an issue that has `development` and `tech-review-completed`, in a sprint whose `sprint-announcement` is open, and whose `Depends on` issues are all closed.
*Why:* 14 of the 17 `development` issues had neither tech label. The engineer skips them, and nobody was set to add the label, so they were stuck. A one-off pass by the Tech Lead on 4 Dec cleared them, but new issues arrive every day.

**R2. The Tech Lead works the label.** Each check, the Tech Lead takes every issue labelled `tech-review`. It adds `tech-review` itself only when the owner asks. It never reviews an issue that already has `tech-review-completed`, unless the issue changed. If `tech-review` is added to an issue that already has guidance and nothing has changed, the Tech Lead replies with a link to its guidance and removes `tech-review`.
*Why:* one label, one trigger, one owner (R11). On 4 Dec, three feature issues carried both labels after `tech-review` was added again.

**R3. Two levels of tech review.** The Tech Lead reviews at the feature level on the `amigos-ready` issue (approach, ADR needed or not, risks) and at the task level on each child issue (files, tests, standards). Task-level guidance may link to the feature-level comment. Each guidance comment has a `Level: feature` or `Level: task` line.
*Why:* this is what the Tech Lead does today, and its own role card confirms it. Open question A in the README asks the owner to confirm it.

**R4. Hand off the whole sprint; start in order.** The Scrum Master puts the whole sprint on `development` or `design`, in dependency order and priority order (`P0` first). An issue that waits on an earlier issue of the same sprint is handed off too. It stays in the sprint, and the engineer does not start it until every issue in its `Depends on` line is closed. The engineer checks that itself, because a label for it would lag by one check.
*Why:* `ready` is the groomer's verdict: nothing blocks the issue when it is groomed. `development` means in the sprint. 13 open `development` issues had no `ready` because they wait on earlier issues of the sprint. That is a normal state, not an error.

**R5. The sprint gate.** The Scrum Master opens one issue labelled `sprint-announcement` when a sprint starts (title: `Sprint N started - <theme>`). It closes the issue when the sprint ends. The engineer and designer take `development` and `design` cards only while an announcement is open.
*Why:* the label exists and bots use it, but no role file named it.

**R6. QA labels every verdict.** The QA engineer works issues labelled `qa-ready`, open or closed (a merged pull request closes its issue). For each one it sets exactly one result label and removes `qa-ready`:

- `qa-passed`: every test that applies has passed.
- `qa-failed`: a test failed. QA opens a defect issue labelled `fix` and `sprint-planning`, linked to the original. When the engineer fixes it, the engineer adds `qa-ready` again, and QA removes `qa-failed` when it retests.
- `qa-deferred`: some tests can run only after a deploy. QA comments which tests, why, and in which environment they will run. It keeps `qa-deferred` until they have run.

Every verdict comment names the commit that was tested. Only one of the three result labels is on an issue at a time.

Each check, QA also reads the issues labelled `qa-deferred`, open or closed. Once the change is deployed and the post-deploy tests have run on that commit or a later one, QA swaps `qa-deferred` for `qa-passed` or `qa-failed`.

Recommended: the owner does not promote a release to `prd` while any of its issues is `qa-failed` or `qa-deferred`. CONFIRM.

*Why:* a verdict inside a comment is hard to count and filter. Labels show the owner the test state on the board. `qa-deferred` is needed because some tests, such as post-deploy API tests, cannot run before a deploy.

**R7. The reviewer labels its verdict. The engineer clears a failure it has fixed.** On a pass, the code reviewer adds `review-passed`. On a fail it adds `review-failed`. GitHub refuses a formal approval or request-changes on a pull request opened from the same account (all bots share one), so the reviewer posts its verdict as a comment and sets the label. It reviews pull requests labelled `development-review` and the QA engineer's test pull requests labelled `qa-code-review`. When a newer commit fails review, the reviewer removes `review-passed`. The reviewer never removes `review-failed`. The engineer removes it, after it has pushed the fix on the same branch and the pipeline is green, and comments on what changed. The reviewer then reviews the new commit. If the reviewer passes a commit while `review-failed` is still on, it says so in a comment and the engineer removes the label. The reviewer changes no other label. The reviewer also watches the pull requests it has marked `review-failed`: each check, it re-reviews any such pull request that has a commit newer than its last review, whether or not the engineer has removed the label yet.
*Why:* the labels exist, but the reviewer role file said "no labels". Only two pull requests carry them, while nine pull requests with `development-review` were merged. The owner can see at a glance which merged PRs had a review. The engineer clears `review-failed` because it is the one who knows the fix is done (the engineer's own card said so; the first version of this file had the reviewer clear it, which clashed).

**R8. Architecture findings get planned.** The architect adds `sprint-planning` to every `architecture-review` issue, so the Scrum Master plans it. The groomer adds `ready` and a priority when no decision is open.
*Why:* 3 of the 4 open `architecture-review` issues had `ready` but no `sprint-planning`, so nobody would ever plan them.

**R9. The designer merges design pull requests (owner confirmed).** The designer squash-merges its own `design/` pull request once `ba-approved` is on, checks are green, and `ba-changes-requested` is off. This is an exception to "a bot never merges". The owner confirmed it in a direct instruction to the designer, for design pull requests only.

**R10. Answered means closed.** The BA closes a `ba-clarification` issue when its answer is on the issue and any spec change is merged.
*Why:* 18 were open and none had ever been closed, the oldest for over a day.

**R11. One owner per label.** Only the "Added by" bot adds a label, and only the "Removed by" bot removes it. A bot that finds a label wrong comments on the issue and tells the owner. It does not fix another bot's label.

**R12. `ready` follows the dependencies.** Each check, the Backlog Groomer looks at the `sprint-planning` issues that lack `ready`. When every issue in an issue's `Depends on` line is closed and no owner decision is open, it adds `ready`.
*Why:* `ready` tells everyone which groomed issues nothing blocks. Four issues were unblocked when their dependency merged, and none got `ready`, because the groomer's rule covered `ready` only at the time of grooming.
