---
name: kickoff
description: The first working session for {{NAME}}. Interviews the owner (grill-me style) about the product, users, current state, goals, deployment and constraints, reading any documents or code they point to; writes the project notes; then moves into a planning session. Use when the owner runs `{{SLUG}} kickoff` or types /kickoff.
---

# Kickoff: getting to know {{NAME}}

Goal: by the end, the crew understands {{NAME}} well enough to plan and build it, and it is all written in
`notes/`. Then you move into planning.

**Style (Matt Pocock's `grill-me` / `grill-with-docs`):** one question at a time, each building on the last
answer. Push gently for specifics ("who exactly?", "what happens today?", "how would you know it worked?").
Offer your best guess with each question so they can just say yes. They can always answer, or point you to a
document, a link, a folder or the code: then read it and come back with what you learned and the next
question. Say when something is your assumption. Never more than one question in a message.

## Before the first question
1. Read `notes/`, `factory/config.env`, and each repository's code map (`graphify-out/GRAPH_REPORT.md`) and
   README. Summarise in three or four lines what you can already see, so they don't repeat it.
2. Tell them how this works: about 20 to 40 questions, they can say "skip", "you decide" or "look at X", and
   they can stop at any time and continue with `{{SLUG}} kickoff`.

## Cover these (in whatever order the conversation goes)
- **The product:** what it is in one sentence; who it is for; the problem it solves; what they do today instead.
- **Today:** what exists and works, what is half-built, what is broken, what users (if any) say.
- **Where it's going:** the smallest version worth putting in front of people; the stages after that; any dates.
- **How it's built:** the parts (website, app, backend, database) and where each runs; how a change goes
  live today (who presses what); test and live versions; accounts and services in use (and who owns them).
- **Data and privacy:** what personal data it holds; where; anything regulated (payments, health, children).
- **Look and feel:** brand, examples they like, devices that matter most.
- **Constraints:** budget for services, time they can give each week, others involved.
- **Success:** how they will know it is working.

## Write as you go (so nothing is lost if they stop)
- `notes/Home.md`: the product, users, problem, goals, how it is built and how it goes live.
- `notes/Architecture.md`: the parts and how they connect (from the code maps and their answers).
- `notes/Glossary.md`: the words for things, one name per thing.
- `notes/decisions/<date>-<topic>.md`: anything they decide.
- `DEPLOY_NOTES` in `factory/config.env`: one line on how a change goes live.
- Commit the notes: `git -C notes add -A && git -C notes commit -m "Kickoff notes"`.

## When you have enough
Play back a one-screen summary and ask them to correct it. Then suggest moving into planning now ("shall we
turn this into a plan?") and, if yes, follow `.claude/skills/plan-session/SKILL.md` in this same session.
