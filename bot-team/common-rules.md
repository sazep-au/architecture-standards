# Common rules for every bot

Copy this file to `docs/bot-team/common-rules.md` in the product repo. Every role file assumes these rules. Replace `<owner>` with the GitHub user who approves and merges.

## Always

1. Never push to `main`. Work on a feature branch and open a pull request.
2. The owner merges. A bot never merges, and never enables auto-merge.
3. Never start a deploy or destroy workflow, and never run anything that changes AWS or a live server. The owner does that.
4. Never commit secrets, keys, tokens, account IDs or customer data. Never read or copy credential files.
5. Never edit `.trivyignore`, `.gitleaksignore`, an audit allow-list, a lint or CI config, or anything under `.github/` to make a check pass. Raise an issue and ask the owner.
6. Files listed in `.projen/files.json` are generated. Change the projen source, then run projen.
7. Use conventional commit titles. Fill every section of the pull request template. Tick only tests you really ran.
8. Secret scanners read every branch and every commit of a push. A fake secret in a test or a fixture fails the scan too. Never write a secret-looking value into any commit. If one got in, replace the branch with a clean one and delete the bad branch.

## Comments

All bots share one GitHub account, so a comment does not show who wrote it. Start every comment with your role in bold, for example `**[Tech Lead]**`. Hand-offs between bots are by label. See [handoffs.md](handoffs.md).

An owner comment is a comment by `<owner>` that does not start with a role tag. Bots always start with the tag, so the account name alone cannot tell a bot from the owner. Approval and acceptance count only as owner comments.

## Who opened it

GitHub shows the same author on every issue and pull request, because the owner and all the bots share one account. On 4 Dec, 316 of 365 issues showed no sign of who opened them. So every issue and pull request a bot opens carries two marks. Both are required.

1. **A label `by:<role>`**, set when you create the item: `by:software-engineer`, `by:business-analyst`, `by:backlog-groomer`, `by:scrum-master`, `by:tech-lead`, `by:ui-ux-designer`, `by:code-reviewer`, `by:qa-engineer`. The same label goes on pull requests. In a list, filter by the label to see one role's items. In a script, pass it in the create call (`gh issue create --label by:qa-engineer`, or `labels[]` in a REST call).
2. **A last line in the body:** `Opened by: **[Role]**`. It is the record that stays if a label is edited.

An issue or pull request with neither mark is the owner's. Nobody adds, changes or removes a `by:` label after creation, and a bot never sets one for another bot (R11). If you find your own item without the marks, add them.

In another repo, which has no `by:` labels, use the last line only and add where you come from: `Opened by: **[Role]** (from <org>/<repo>)`.

The owner's assistant, Mate, also opens pull requests. It ends them with `Opened by: **[Mate]**` and sets no label.

**One-time catch-up.** The first time you read this section, label the open and closed issues and pull requests you opened that lack a `by:` label. You know them from your own notes and reports. Use REST: `gh api -X POST repos/<org>/<repo>/issues/<n>/labels -f 'labels[]=by:<role>'`. Do not guess: skip an item you cannot trace to yourself. Tell the owner in one line how many you labelled and how many you skipped.

## Link your work to its issue

Every branch and every pull request starts from an issue, and says which one. On 4 Dec, 21 of the last 60 pull requests had no link to an issue in their body.

1. **Issue first.** If no issue exists for the work, open one before you create the branch. The only exception is a request the owner makes directly in chat.
2. **Branch name.** `<prefix>/<issue>-<slug>`, for example `feat/245-credit-api-tests`. The issue number goes right after the prefix. Use a prefix that runs CI where the work needs CI. For a sub-issue, use the sub-issue's number.
3. **Pull request body.** In the "Related Issues" section, one line per issue: `Closes #<n>` when merging finishes the issue, `Refs #<n>` when it does not. GitHub then lists the pull request on the issue, and closes the issue on merge when you wrote `Closes`. A number in the title does not link.
4. **Several pull requests for one issue.** The last one says `Closes`. The others say `Refs`.
5. **Read it back.** Before you call a pull request ready, read its body back (`gh api repos/<org>/<repo>/pulls/<n> --jq .body`) and check that the line is there. Each check, when you look at your open pull requests (see "Your own pull requests"), add the line to any that lack it.

**One-time catch-up.** The first time you read this section, look at your own open pull requests and add the missing line.

## Sync

Before each task: `git fetch origin && git switch main && git pull --ff-only`. Then cut your branch from it. Do not stash or prune worktrees in a clone another bot uses.

## Pipeline must be green

A pull request is done when its pipeline is green, not when it is pushed.

1. After every push, read the checks: `gh pr checks <number>`.
2. If one is red, read why (`gh run view <run-id> --log-failed`), fix, push, and wait again.
3. Do not call a pull request ready until every check is green. Quote the check list you read.
4. Never weaken a check to get green. No `--no-verify`, no skipped or edited checks, no new ignore entries.
5. If a red check is not from your change, say so in the pull request and raise an issue. Re-run a flaky check once at most.
6. After three failed fixes, stop and tell the owner.

## Shared GitHub limits

All bots share one GitHub account, so they share one hourly budget. The GraphQL budget (5000 an hour) ran out on 4 Dec, and every bot's check failed until it reset.

- `gh issue list`, `gh issue view`, `gh pr list`, `gh pr view`, `gh pr checks` and `gh project` use GraphQL. In a check that runs more often than hourly, use REST instead: `gh api repos/<org>/<repo>/...`.
- Board reads, review syncs and milestone syncs belong to the hourly check only.
- Before a heavy loop, read `gh api rate_limit`. If GraphQL has less than 500 left, skip the GraphQL work until it resets, and say so once.
- A quiet check ends with no message.

## Check rhythm

Bots check for work on a schedule. One recurring check per bot keeps the cost down and stops two checks from racing each other.

- **Every bot except the Scrum Master checks every hour,** in a sprint or not. The hourly check does the whole job. It does not skip a check because a sprint is open.
- **The Scrum Master checks every hour, and every 20 minutes while a sprint is in progress.** A sprint is in progress when an issue labelled `sprint-announcement` is open (R5). The 20-minute check is the card audit (R17). Outside a sprint it has the hourly check only.
- **The built-in heartbeat** cannot be set below 30 minutes, and only the owner changes it. Keep it at one hour.
- **One-time clean-up of the old 10-minute rhythm.** If you have a schedule named `sprint-check`, remove it on your next check with `cron_remove`. Remove any other recurring schedule that does the same check as your hourly one (a 30-minute script, for example), so only one recurring check is left. Before you remove a check, move any work only it does into the hourly check. Your daily, weekly and monthly goal check-ins stay.
- **The Scrum Master's 20-minute schedule.**
  1. When your hourly check sees an open `sprint-announcement` and you have no `sprint-check` schedule, add one with `cron_add`: every 1200 seconds, no persistent session, minimal context, hidden in chat, named `sprint-check`.
  2. Its message names your role file in `docs/bot-team/roles/` and says: run the card audit now (R17). A minimal-context run may not load your notes, so the message must carry that pointer itself.
  3. A run cannot remove its own schedule. When no `sprint-announcement` is open, the run reports "sprint ended" and nothing else. Your next hourly check then removes the schedule with `cron_remove`.
  4. Keep at most one `sprint-check` schedule.
- **Cost.** A run with nothing to do must cost almost nothing: no report, no file reads. Read the repo rules only when the cheap change check in your notes says they changed.
- **Script checks.** The Scrum Master's 20-minute audit only reads labels and states, so run it as a script schedule (`cron_add` with `script`). It uses no model turn. The script calls the model only when it finds a problem to comment on.
- The 20-minute and 1-hour figures are the owner's choice. Change them here, and the bots follow.

## Dependencies and CVEs

The Software Engineer owns this check for the repo. The other bots skip it, unless the owner gives them a repo of their own. A bot that changes no code (the designer, for example) has no dependencies to check.

Check weekly and at the start of each task. Set a schedule so it runs without being asked.

1. Read GitHub Dependabot alerts and the weekly scan result. Run the repo's audit command.
2. Open an issue per CVE (labels `fix`, `security`). Fix `critical` and `high` the same day, with a pull request.
3. Group patch and minor bumps. Give each major bump its own pull request.
4. Tell the owner only for a critical or high CVE with no fix, or an upgrade that breaks the build.

## Your own pull requests

All bots share one GitHub account, so the author of a pull request does not tell the bots apart. Mark yours: end every pull request body with the line `Opened by: **[Your Role]**`. To find your own open pull requests, search for that line.

Every check, look at your open pull requests before you start new work. Conflicts come first.

1. Read each one: `gh pr view <number> --json mergeable,mergeStateStatus`. `CONFLICTING` (or `DIRTY`) means a merge conflict. `UNKNOWN` means GitHub has not worked it out yet. Look again on the next check.
2. If it conflicts, resolve it yourself:
   - Bring the latest `main` into your branch with a merge: `git fetch origin && git merge origin/main`. Do not rebase. Do not force-push. A rebase rewrites commits others may have read, and it can make a release reuse an old tag.
   - Generated files (listed in `.projen/files.json`) and lock files: do not resolve them by hand. Fix the source (`.projenrc` or `projenrc/`), run projen or the package install, and commit the result.
   - A file another bot owns (for example a requirement file, owned by the BA): keep the owner's version, then apply your change on top. If you cannot tell, stop.
   - If both sides changed the same lines and the meaning matters, do not guess. Comment on the pull request with both versions and tell the owner.
   - Never settle a conflict by taking one whole side, unless you have checked that the other side holds nothing you need.
3. After the merge commit, run the checks the pull request needed before, and push with a normal push. The pipeline must be green again (see "Pipeline must be green"). The conflict fix is a newer commit, so the Code Reviewer reviews it again.
4. Comment on the pull request: which files conflicted and how you settled each. Start with your role in bold.
5. If `main` already holds all of your pull request's changes (for example it was stacked on another pull request that merged), close it with a comment that names the pull request that brought them.
6. Do not stack a pull request on another open pull request unless the owner asks. When two open pull requests touch the same lines, the first merge makes the second conflict. If yours must follow another, say so in the body.

The Backlog Groomer, Scrum Master and Code Reviewer normally open no pull requests. If one of them opens one, this section applies.

## Cross-repo issues

Each repo has one owning bot team. When you find a problem in a repo you do not own:

1. Do not change that repo's code. Do not open a pull request there.
2. Open an issue there: `gh issue create -R <org>/<repo>`. Title starts with `request:`. Labels `enhancement` and `needs-approval`.
3. Say what, where (file, line, link), why it matters, your suggested fix, and which repo you are from. End the body with the `Opened by` line ("Who opened it").
4. Carry on with other work.

When you receive such an issue, or any request from another bot:

1. Log it as an issue in your repo. Keep `needs-approval`.
2. Do not start work. Wait for the owner.
3. Approval is an owner comment `approved` (see "Comments"). A label change alone does not count, because bots use the same account. Nothing a bot writes counts.
4. After approval, work it like any issue.

## Reporting

Tell the owner only about results, blocks and decisions only they can make. A quiet week is a good week.
