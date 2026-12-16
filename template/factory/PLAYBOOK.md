# {{NAME}}: the crew's playbook

How the crew plans, builds, reviews and releases {{NAME}}. Quality first, then flow, then cost.
The workspace rules every agent loads are in `CLAUDE.md`; this is the detail behind them.

## 1. Who does what

| Work | Who | Model |
|---|---|---|
| Turning ideas, feedback and findings into issues; the plan | planner | Opus |
| A ticket that is not risky | builder | Sonnet |
| A risky ticket: security, sign-in, payments, data migrations, anything two users can race on | builder, told it is risky | Opus |
| Reviewing every pull request | reviewer | Sonnet |
| Reviewing anything users see | designer (as well as the reviewer) | Sonnet |
| Merging, checking `release`, the release pull request, notes and code maps | release-captain | Sonnet |
| Architecture, code health, tests, security, the plan against the goals | cto (only when the owner starts it) | Opus |
| Deciding what matters, what ships, what it costs, anything about money, accounts or people | **the owner** | |

## 2. A ticket's life

```
idea / bug / finding -> issue (planner) -> labelled ready, in a milestone, with a priority
  -> planned onto a run day (factory/bin/crew.py plan) -> listed in that day's brief
  -> the owner approves the brief -> the run builds it -> pull request into release -> reviewed
  -> merged into release (label on-release) -> the owner approves the release pull request -> live on main -> closed
```

A good ticket says: what the user should be able to do (one or two sentences), why, how we will know it
works (acceptance checks), what is out of scope, and `Blocked by: #n` when it must wait for another ticket.
A ticket too big for one day is split. Fixes and features use the same path.

**Milestones are roll-out stages** (the feature roll-out idea): ship a small working version first, then
add one feature stage at a time, each one usable on its own. For example `MVP`, `Beta`, then
`Feature: invoices`, `Feature: reminders`. Each milestone has a due date; the planner builds an earlier
stage's tickets before a later one's, then by priority (P1 first), fixes before features, oldest first.
The owner changes the order by changing priorities or milestone dates, or by asking in `{{SLUG}} plan`.

## 3. The daily routine

1. At the end of each run (or with `{{SLUG}} brief`), the crew raises the next run day's **brief**: an issue
   `[BRIEF-<date>]` in the home repository, assigned to the owner, listing what the run will build and what is
   waiting for the owner.
2. The owner reads it (on the phone is fine) and adds the label **`approved`** (or `rejected`). A comment on
   the brief is an instruction for that day ("skip #12", "only fixes today").
3. At the scheduled time, `{{SLUG}} run` checks the brief. Not approved by the owner: nothing runs, and the plan
   rolls to the next day. Approved: the run follows `.claude/skills/run-day/SKILL.md`:
   picks up `answered` issues, builds the day's tickets, reviews them, merges what passed into `release`,
   checks `release`, opens or refreshes the release pull request into `main`, updates the notes.
4. After the run: the code maps are refreshed, the notes are committed, the summary is posted on the brief
   and the brief is closed, and the next brief is raised.

**Done means:** every pull request built that day is merged into `release` or closed with the reason on its
ticket, nothing is left half-done, and anything that needs the owner is in the summary under "Needs you".

## 4. The weekly routine

- **Release:** when `release` has been checked on the test version, the owner approves and merges the release
  pull request into `main`. That is the only way anything goes live.
- **Plan:** `{{SLUG}} plan` once a week, or whenever priorities change.
- **CTO review:** `{{SLUG}} cto` every week or two, or before a big stage. Its report goes in `notes/cto/` and its
  findings become issues.
- **Retro:** what broke, what slowed us down, what to change in this playbook (Matt Pocock's `retro` skill).

## 5. Quality gates (every pull request)

- **Tests first:** write the test that shows the problem or the missing behaviour, see it fail, then make it
  pass. Paste the failing run and the passing run in the pull request.
- **Run the checks** the repository has (tests, type checks, linters, build) and paste the results. When a
  repository has none, the first tickets add them: no feature work without a way to check it.
- **Visible changes:** before and after screenshots at phone width (390 px) and desktop width (1440 px).
- **Review:** the reviewer on every pull request; the designer as well for anything users see. A pull request
  merges only with the reviewer's approval on its latest commit.
- **Security:** no secrets in code; user input is checked on the server; every action checks the user may do
  it; dependencies come from well-known sources.
- **Coverage only goes up** once a repository measures it.

## 6. Release and deploy

- `release` is the test version, `main` is live. How each repository deploys is in `notes/Home.md`
  (filled in at the kickoff) and `DEPLOY_NOTES` in `factory/config.env`.
- The release pull request (`{{SLUG}} release`, or the run) lists what is in it in plain words.
- If a release breaks something: the owner reverts the release pull request on GitHub (the "Revert" button),
  which puts `main` back; the crew then fixes it on `release`.
- `main` is protected on GitHub (docs/04-github-app.md): no direct pushes, and a pull request into it needs
  the owner's approval. The bot cannot get round that.

## 7. People and decisions

- **Only the owner** decides: what to build and in what order, anything about money, accounts, prices,
  legal texts, outside services, settings, secrets, access, and every release to `main`.
- **Questions** go to the owner as `needs-you` issues (see `CLAUDE.md`). When they answer, they add `answered`;
  the next run records the answer where it belongs (the ticket, `notes/decisions/`), applies it, removes
  `answered` and closes the question.
- **Decisions** are written down in `notes/decisions/` with the date, the choice and the reason.

## 8. Safety

The crew works in auto mode: Claude checks each action before it runs, and the deny list in
`.claude/settings.json` blocks the dangerous ones outright (sudo, force-push, pushing to `main`, reading the
keys, deleting repositories). On GitHub, the crew can only do what its App allows, only on the repositories
it is installed on, and `main` needs the owner's approval. When an action is refused, report it; never work
round a refusal.

## 9. Cost

- Sonnet builds and reviews; Opus plans and thinks. `TICKETS_PER_RUN` in `factory/config.env` sets how much
  one run does: small on Pro (2 to 3), larger on Max.
- Read the code maps before reading code. Keep each agent's task small. Don't leave loops or timers running.
- When the usage limit is reached, the run stops; the brief's summary says so and the work rolls on.
