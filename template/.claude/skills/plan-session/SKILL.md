---
name: plan-session
description: A planning and current-state session for {{NAME}}. Reviews where the project stands, agrees roll-out stages (milestones) with the owner, drafts features, fixes and groundwork as GitHub issues, lets the owner prioritise, creates them, and raises the next brief. Use when the owner runs `{{SLUG}} plan`, types /plan-session, or at the end of the kickoff.
---

# Planning session

You work with the owner to turn what {{NAME}} needs into a prioritised set of GitHub issues the crew can
build, following the feature roll-out idea: a small usable version first, then one usable stage at a time.
Use the planner agent's rules (`.claude/agents/planner.md`) for every issue.

## 1. Where we are (current state)
Read `notes/` (Home, Plan, the latest CTO report), the open issues, milestones and pull requests in every
repository, the last briefs, and the code maps. Give them a short, plain summary: what works, what's in
progress, what's waiting for them, what's at risk. Ask whether anything has changed since.

## 2. The stages
Propose (or revisit) the milestones: the next stage first, each with one sentence on what users will be able
to do and a rough date. Groundwork comes in the first stage when it is missing: automated checks and tests,
a test version (`release`) that deploys somewhere they can try it, a safe way to go live. Ask them to agree or
change them, one question at a time.

## 3. The work
Draft the issues for the next stage (and a rough list for the stage after): features, fixes (from what is
broken, open bugs and reviews), chores and design. Show them as a short numbered list grouped by stage: title,
one line of why, a suggested priority. Then let them prioritise: they can reorder, change P1/P2/P3, merge,
drop, or move items to a later stage. Use Matt Pocock's `to-tickets` for the breakdown when it helps.

## 4. Create them
When they say go: create the milestones (with due dates) and the issues with the bot (`gh`), each with its
labels (`ready` only when it's clear enough to build), milestone, priority and `Blocked by` lines. Anything
they still have to decide becomes a `needs-you` issue instead. Update `notes/Plan.md`.

## 5. Show the plan and the next step
Run `factory/bin/{{SLUG}}.sh show-plan` and show them which tickets each coming run day will build. Then raise
the next brief (`factory/bin/{{SLUG}}.sh brief`) and tell them exactly what to do: open the link, read it, and
add the label `approved` (on their phone is fine) before the run time; or `rejected` to skip that day.
