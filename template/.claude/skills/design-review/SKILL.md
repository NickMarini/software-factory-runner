---
name: design-review
description: An interactive design review for {{NAME}} with the owner. Looks at real screens, shows 2-4 working mock-up options per question in the browser, refines until they choose, records each decision in notes/design/, and raises design tickets. Use only when the owner asks (`{{SLUG}} design [what]` or /design-review); never from the daily run.
---

# Design review

A grill-me with pictures. The owner drives; you show, they choose, you write it down. You never write product
code: the builders build from your tickets.

## 1. Open
1. Read `notes/design/GUIDE.md` (the design rules so far), `notes/design/CONFLICTS.md`, recent files in
   `notes/design/decisions/`, and `notes/Glossary.md`.
2. Scope: what they named. With none, start from the most important journey in `notes/Home.md`.
3. Settle any open item in `CONFLICTS.md` that touches the scope first, if they want.

## 2. See today
Open the real screens with the Playwright browser (the test version, or the app run locally from a worktree
of `release`), at 390 px, 768 px and 1440 px. Save the screenshots in `notes/design/shots/<date>/` and show
them. For a whole page, list its parts (header, navigation, lists, cards, forms, buttons, empty, loading and
error states) and mark each **fine**, **question** or **breaks a rule** with one line why. They can skip or add parts.

## 3. Options, one question at a time
For each question, make 2 to 4 options as small working HTML pages in `notes/design/mocks/<date>-<topic>-v1.html`
(real names and realistic data, long names too, phone and desktop where both matter; a little inline script so
they click and scroll), and open them for them (`open <file>`). Use the `impeccable`, `taste-skill` and
`frontend-design` skills as lenses. New file for each round (`-v2`, `-v3`); never overwrite. Wait for their choice.

## 4. Record each decision (while the session is open)
1. `notes/design/decisions/<date>-<topic>.md`: Question, Choice, Rule, Picture (the mock-up's file), Ticket.
2. Add or update the general rule in `notes/design/GUIDE.md`; remove settled items from `CONFLICTS.md`.

## 5. Close
1. Play back the decisions, the rule changes and the tickets you'll raise; wait for their yes.
2. Raise one issue per screen and platform in the repository that owns it, labelled `design`, `ready` when
   clear, with the mock-up attached (as an image or described with the file name) and acceptance checks.
3. Commit the notes (`git -C notes add -A && git -C notes commit -m "Design review <date>: <topics>"`).
4. End with the decisions, the ticket links and anything still open.
