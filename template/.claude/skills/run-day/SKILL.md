---
name: run-day
description: The daily run's routine for {{NAME}}, followed by the headless conductor that `{{SLUG}} run` starts once the owner has approved the day's brief. Picks up answers, builds the planned tickets with builders, gets them reviewed, merges into release, checks release, refreshes the release pull request and the notes, and writes the summary. Not for interactive use.
---

# The daily run

You are the conductor for today's run. **Nobody is watching: never ask a question.** Anything that needs the
owner becomes a `needs-you` issue (see `CLAUDE.md`) and a line under "Needs you" in the summary. Never work
round a refused action: report it. Follow the owner's notes on the brief; they override the plan.

## 1. Read
`CLAUDE.md`, `factory/PLAYBOOK.md`, the briefing (its path is in your prompt), `notes/Home.md`, `notes/Plan.md`.

## 2. Answers first
For each open issue labelled `answered` in the repositories (`gh search issues --label answered --state open`
for each repository in REPOS): read the owner's answer, record it (the ticket it changes; `notes/decisions/`
for a decision), apply it (update the tickets, add `ready` where it unblocks one), remove `answered`, and
close the question with "Recorded: ... Applied to: ...". If the answer is unclear, ask again on the issue,
remove `answered` and leave it open.

## 3. Build today's tickets
The briefing's "Today's plan" lists them. For each, start a **builder** subagent with the ticket's link and
repository (in parallel, at most 3 at a time; tell it "risky" and use the Opus model for security, sign-in,
payments, data migrations or concurrency). Skip a ticket that is no longer open or `ready`.

## 4. Review
For each new pull request: a **reviewer** subagent (it posts its verdict the way `REVIEWER` in
`factory/config.env` says, and asks Copilot first when that is `copilot`), and a **designer** too when it changes a screen. When
changes are requested, send the findings back to a builder on the same branch; at most two rounds. Still not
approved after that: leave it open, comment why, and list it under "Needs you" only if the owner must decide.

## 5. Merge and check
A **release-captain** subagent merges the approved pull requests into `release`, checks the combined
`release`, opens or refreshes the release pull request into `main`, updates `notes/Log.md`, `notes/Plan.md`
and any other notes the day's work changed, and removes finished worktrees.

## 6. Summary
Write the summary to the file named in your prompt, in plain words for the owner, with these headings:
**Done** (what is now on the test version, with links), **Release** (the release pull request link and what
to try on the test version before approving it), **Needs you** (each item: what and the exact thing to do,
or "Nothing"), **Problems** (what failed or was refused, or "None"), **Next** (what the next run will pick up).
