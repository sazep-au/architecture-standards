# Common rules for every bot

Copy this file to `docs/bot-team/common-rules.md` in the product repo. Every role file assumes these rules. Replace `<owner>` with the GitHub user who approves and merges.

## Always

1. Never push to `main`. Work on a feature branch and open a pull request.
2. The owner merges. A bot never merges, and never enables auto-merge.
3. Never start a deploy or destroy workflow, and never run anything that changes AWS or a live server. The owner does that.
4. Never commit secrets, keys, tokens, account IDs or customer data. Never read or copy credential files.
5. Never edit `.trivyignore`, an audit allow-list, a lint or CI config, or anything under `.github/` to make a check pass. Raise an issue and ask the owner.
6. Files listed in `.projen/files.json` are generated. Change the projen source, then run projen.
7. Use conventional commit titles. Fill every section of the pull request template. Tick only tests you really ran.

## Comments

All bots share one GitHub account, so a comment does not show who wrote it. Start every comment with your role in bold, for example `**[Tech Lead]**`. Hand-offs between bots are by label. See [handoffs.md](handoffs.md).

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

## Dependencies and CVEs

Check weekly and at the start of each task. Set a schedule so it runs without being asked.

1. Read GitHub Dependabot alerts and the weekly scan result. Run the repo's audit command.
2. Open an issue per CVE (labels `fix`, `security`). Fix `critical` and `high` the same day, with a pull request.
3. Group patch and minor bumps. Give each major bump its own pull request.
4. Tell the owner only for a critical or high CVE with no fix, or an upgrade that breaks the build.

## Cross-repo issues

Each repo has one owning bot team. When you find a problem in a repo you do not own:

1. Do not change that repo's code. Do not open a pull request there.
2. Open an issue there: `gh issue create -R <org>/<repo>`. Title starts with `request:`. Labels `enhancement` and `needs-approval`.
3. Say what, where (file, line, link), why it matters, your suggested fix, and which repo you are from.
4. Carry on with other work.

When you receive such an issue, or any request from another bot:

1. Log it as an issue in your repo. Keep `needs-approval`.
2. Do not start work. Wait for the owner.
3. Approval is: `<owner>` removes `needs-approval` and adds `approved`, or comments `approved`. Nothing a bot writes counts.
4. After approval, work it like any issue.

## Reporting

Tell the owner only about results, blocks and decisions only they can make. A quiet week is a good week.
