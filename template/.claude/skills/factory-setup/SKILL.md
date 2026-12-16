---
name: factory-setup
description: Part 2 of the Software Factory Runner setup for {{NAME}}. Walks the owner through choosing the repositories, the crew's tools, the GitHub App and branch protection, the skills, the notes and Obsidian, and the schedule, one step at a time, explaining each. Use when the owner types /factory-setup or setup.sh hands over.
---

# Setting up {{NAME}}'s crew (part 2)

The owner has just run part 1 (`setup.sh`): their subscription, the Mac tools, their GitHub sign-in and the key
for scheduled runs are done. Now you finish the setup **with** them. They are not an engineer.

**How to talk:** one step at a time. For each step say what it is, why it matters, and what they will see, in
two or three plain sentences. Ask one question at a time and wait. Never paste long commands for them to
type when you can run them yourself; when only they can do something (a click in the browser), give numbered
steps and wait for them to say it's done. Never ask for passwords or keys in the chat: secrets never go
through the conversation.

The runner lives in `~/.software-factory/runner` (its `docs/` are the walk-throughs; open them for them with
`open <file>` when useful). The step scripts are in `~/.software-factory/runner/lib/steps/`. The project's
settings are in `factory/config.env` here. Keep a checklist of the steps below (1 to 9, with 3b) and show it at the start and
after each step, ticking off what is done, so they always know where they are. If they stop half-way, the next
`/factory-setup` picks up: check what is already in place before redoing anything.

## 1. The repositories
1. Look at what is in this folder already (`ls`, and `git -C <dir> remote get-url origin` for any repository).
2. Ask which GitHub repositories this project uses (they can paste the GitHub links). Ask which one is the main
   one: it will hold the daily briefs and the planning issues. If they have none yet, offer to create them with
   their own GitHub sign-in (`gh repo create <name> --private`) after they agree to each name.
3. Write `REPOS` (owner/name, space-separated) and `HOME_REPO` into `factory/config.env`. Check `OWNER_LOGIN`
   is their GitHub username.

## 2. The crew's own tools
Run `bash ~/.software-factory/runner/lib/steps/20-tools.sh`. Explain: the crew gets its own Python and, if
needed, its own Node, kept in `~/.software-factory/tools`, so nothing they already have is changed.

## 3. The crew's GitHub identity (the GitHub App)
Open `~/.software-factory/runner/docs/04-github-app.md` for them and go through it **with** them, a step at a
time: why (their own rights never go to an agent; the crew gets only the rights listed, only on the chosen
repositories), creating the App in their browser with exactly the permissions listed, generating the private
key (it downloads to Downloads), installing it on only this project's repositories. Then ask for the App ID
(a number on the App's page; it is not a secret) and run:
`bash ~/.software-factory/runner/lib/steps/40-github-app.sh {{SLUG}} <app-id>`
It moves the key out of Downloads into the secrets folder and checks the App. If the check warns about extra
rights, help them remove them.

Then **protect `main`** on each repository (same doc, "Protect main"): a ruleset that blocks direct pushes
and force-pushes and needs one approval for pull requests into `main`. Explain why: the crew can never put
anything live without them.

## 3b. A second reviewer (their choice)
Every pull request is already reviewed by the crew's own reviewer. Explain the two ways to make reviewing
stronger and fully automatic, and let them choose (or neither, for now):
- **A reviewer App** (no cost, about 10 more minutes now): a second GitHub App, the reviewer bot, made the same
  way as the first but with fewer rights (`docs/04-github-app.md`, "Optional: a reviewer App"). Its approvals
  are real GitHub approvals, so they can make `release` require one, and merges into `release` can then happen
  automatically once approved.
- **GitHub Copilot** (a paid Copilot plan, very little setup): Copilot gives a second opinion on every pull
  request from a different company's AI, and the crew's reviewer weighs it (`docs/07-optional-extras.md`).
Then run `bash ~/.software-factory/runner/lib/steps/45-reviewer.sh {{SLUG}} none`, or `... app <reviewer-app-id>`
after they have made and installed the reviewer App, or `... copilot` (if Copilot isn't signed in, it tells them
how: `copilot`, then `/login`, then `/exit`; ask them to do that in a separate Terminal window). They can change
their mind later with the same command.

## 4. The repositories, ready for the crew
Run `bash ~/.software-factory/runner/lib/steps/50-repos.sh {{SLUG}}`. Explain what it did: cloned the
repositories into this folder (or used the ones here), set the crew's bot as the committer, made the
`release` branch (the test version), created the crew's labels, and drew each repository's code map.

## 5. Skills
Run `bash ~/.software-factory/runner/lib/steps/30-skills.sh {{SLUG}}`. Then tell them, in a short list, what
they now have and when it kicks in (`docs/03-skills.md` has the plain-words version; open it for them). Say they
load the next time Claude starts in this folder.

## 6. Notes and Obsidian
Explain `notes/`: the project's memory, written by the crew and by them, in plain Markdown files, kept in
step with the code by every crew member. Recommend Obsidian to read it (`docs/06-notes-and-obsidian.md`:
links between notes, search, a graph of how things connect; free). If they want it, run
`bash ~/.software-factory/runner/lib/steps/70-obsidian.sh {{SLUG}}`.

## 7. The schedule
Explain the daily loop (`docs/05-daily-routine.md`): the crew raises a brief, they approve it on GitHub, the
run builds at the set time, the summary lands on the brief. Ask: which days, what time (the Mac must be
on; if asleep, it runs when it wakes), and how many tickets per run (recommend 2 to 3 on Pro). Save
`TICKETS_PER_RUN`, then run `{{SLUG}}.sh schedule <HH:MM> <days>` (the file is `factory/bin/{{SLUG}}.sh`).

## 8. Optional extras (only explain)
Briefly: the Max plan, GitHub Copilot and Google's Antigravity (agy) as extra reviewers or helpers, what
each adds and costs (`docs/07-optional-extras.md`). Install nothing; they can ask later.

## 9. Finish
1. Run `factory/bin/{{SLUG}}.sh doctor` and fix anything it flags.
2. Their own GitHub sign-in on this Mac: explain that the crew never uses it, and that they can sign out
   (`gh auth logout`) for extra safety and sign in again only when they need to create something as themselves. Their choice.
3. Tell them what's next: type `/exit`, then `{{SLUG}} kickoff` in Terminal. The kickoff interviews them about
   the project and then plans the first work with them. Remind them of `{{SLUG}}` on its own for the command list.
