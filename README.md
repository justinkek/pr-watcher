# pr-watcher

Watch a pull request in the background and be told about each new comment, finished check, merge conflict, fall behind its base, or merge.

## What it does

`/pr-watcher-watch-pull-request` starts `scripts/pr-watch` in the background after you open a pull request. It prints one line for each of these, and each line says what to do next:

- a new comment, inline comment or review from someone other than the agent
- the checks on the head commit all finished, passed or failed
- a merge conflict with the base, or the branch falling behind it: the line says to merge the base in, never to rebase or force-push
- the pull request merged (exit 0) or closed (exit 3), which ends the watch

It listens with `gh event listen`, reads the pull request afresh after each event so a repeated or missed one is harmless, and reads it every five minutes besides. Where `gh` cannot listen it polls every minute. It writes nothing to the pull request or the branch. Comments that start with `[agent]` are the agent's own and are skipped.

A short set of rules is printed once at the start of a session: run the skill after opening a pull request, where the script is, start every comment or reply you write on the pull request with `[agent] `, and merge the base in rather than rebasing or force-pushing a pushed branch.

To read and work through the review comments a line points at, the [pr-comments](https://github.com/justinkek/pr-comments) plugin has `/pr-comments-review-comments`. This plugin works without it: a line offers that skill only where pr-comments is installed, and `gh api` always reads the comment.

## Settings

Environment variables, all optional.

| Variable | Default | What it does |
| --- | --- | --- |
| `PR_WATCH_EVENTS` | on | `off` reads the pull request on a timer and never listens |
| `PR_WATCH_INTERVAL` | `60` | seconds between reads when polling |
| `PR_WATCH_FALLBACK_INTERVAL` | `300` | seconds between reads while listening, in case an event was missed |
| `PR_WATCH_SETTLE` | `2` | seconds to wait for more events before reading |
| `PR_WATCH_AGENT_MARKER` | `[agent]` | what an agent's own comments start with |
| `PR_WATCH_GH` | `gh` | the program to run in place of `gh` |
| `PR_WATCH_STATE_DIR` | a folder under the temp folder | where what was already reported is kept |

## What it costs

| When | Tokens |
| --- | --- |
| A session starts | about 150 |
| Every prompt | 0 |
| The skill listed in the menu, every session | about 60 |

It calls no model.

## Installing

<!-- ai-plugin-sdk install -->

Copy/paste into your CLI prompt:

```text
Install the pr-watcher plugin from https://github.com/justinkek/pr-watcher, refer to the repo's INSTALL.md for instructions.
```

Or 🔗 [check the installation instructions](INSTALL.md).

See 🔗 [product compatibility](COMPATIBILITY.md) for what installation,
hooks and reloads support on each product and surface.

<!-- ai-plugin-sdk install end -->
