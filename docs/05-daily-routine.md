# 05 The daily routine

## The loop

```
end of a run ──▶ the crew raises tomorrow's BRIEF (a GitHub issue, assigned to you)
                         │
            you read it and label it  approved   (or rejected)
                         │
at the set time ──▶ the run checks the brief ──▶ not approved by you: nothing runs, the plan rolls on
                         │ approved
                         ▼
   answers picked up ─▶ tickets built ─▶ reviewed ─▶ merged into release ─▶ release checked
                         ▼
   summary posted on the brief ─▶ brief closed ─▶ next brief raised ─▶ (notification if it needs you)
```

## The brief

Each brief is an issue titled `[BRIEF-2026-12-18] Bloom: plan for 2026-12-18` in your main repository. It
lists what the run will build and anything waiting for you. **Your part:**

- Add the label **`approved`** to let the run go ahead. Only *your* label counts: the crew can't approve itself.
- Or **`rejected`** to skip that day.
- **Comment** to steer the day ("only fixes today", "skip #14", "do #20 first"). The run reads your comments.

You can do all of this from the GitHub app on your phone. If you don't approve by the run time, nothing
runs and the plan rolls to the next run day: no surprises.

After the run, its summary appears as a comment on the same brief: what was done, what's on the test version,
what needs you, what went wrong, what's next.

## Questions from the crew

When the crew needs you, it raises an issue labelled **`needs-you`**, assigned to you, saying what it needs,
why, the options and its recommendation, and exactly what to do. Answer in a comment, then add the label
**`answered`**. The next run records your answer, applies it and closes the question.

## The schedule

The setup sets days and a time (change with `bloom schedule 09:00 1-5`). Your Mac must be on: if it's asleep
at that time, the run starts when it wakes; if it's off, that day is skipped. The run keeps the Mac awake
while it works.

- `bloom pause` skips runs until `bloom unpause` (a busy week, or when you're near your usage limit).
- `bloom status` shows whether it's scheduled, paused or running, and the last runs.
- `TICKETS_PER_RUN` in `factory/config.env` sets how much one run does: 2 to 3 on Pro, more on Max.

## Talking to the crew

- `bloom discuss`: a briefing, then your questions. Nothing is built unless you ask.
- `bloom plan`: re-plan, re-prioritise, add ideas or bugs. Weekly is a good rhythm.
- `bloom design`: a design review when screens need decisions.
- `bloom cto discuss`: the big-picture conversation.

## The CTO

`bloom cto` starts a deep review in the background (an hour or more; you can close the window). The CTO reads
everything, writes a report to `notes/cto/<date>.md` (a five-line summary for you at the top), and turns its
findings into tickets, or into `needs-you` questions where it's your call. Every week or two, or before a big
stage, is a good rhythm. It uses Opus, so it uses a good share of your allowance on Pro.

## Releasing

When the test version has things you want live, the crew keeps a **release pull request** open, from
`release` into `main`, listing in plain words what users will notice and what to try first.

1. Try the test version (how to reach it is in your notes' Home page, set up at the kickoff).
2. On the release pull request: **Files changed**, then **Review changes**, **Approve**, **Submit**.
3. Then **Merge pull request**. That's it: `main` is updated and goes live the way your project deploys.

If something's wrong after a release, press **Revert** on that pull request and tell the crew.
