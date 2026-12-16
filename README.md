# GIANT NOTE HERE! THIS WILL ACCESS YOUR GITHUB IF THAT IS WHAT YOU HAVE ON TERMINAL

This is probably dangerous to users who don't know how to set things up, it gives a lot of control to the agent, but hey,
this should probably be run on a computer which does not matter too much to you or in its own user, and you should probably
have a github of its own for your agent stuff, but you don't, do you? That would just be silly. Anyways, have fun! Ask it to
make itself more secure and it probably will.

Now for the formal AI generated fluff on what to do.

# Software Factory Runner

A crew of Claude agents that builds your software the careful way, on your Mac, while you stay in charge.

You say what you want. The crew interviews you, plans the work with you as GitHub issues, and builds it a
few tickets a day: every change on its own branch, tested, reviewed, put on a test version, and only made
live when you approve it. It keeps notes on everything it learns, so the project never depends on one
person's memory (or one agent's).

**You decide:** what gets built and in what order, what each day's run does (you approve a short plan on
GitHub, even from your phone), and every release. **The crew does:** the building, the testing, the reviewing,
the paperwork.

## Getting started

1. On this page, click the green **Code** button, then **Download ZIP**. Open the ZIP in Finder.
2. Open **Terminal** (press ⌘ Space, type `Terminal`, press Return) and type:

   ```
   bash ~/Downloads/software-factory-runner-main/setup.sh
   ```

   then press Return, and follow along. It takes about an hour, and you can stop and carry on later.

Read [docs/01-start-here.md](docs/01-start-here.md) first if you'd like to know what's coming.

## The guides

| | |
|---|---|
| [01 Start here](docs/01-start-here.md) | What you need, what the setup asks, your first week |
| [02 How it works](docs/02-how-it-works.md) | The crew, the commands, branches and releases in plain words |
| [03 Skills](docs/03-skills.md) | The skills the crew gets, what each does and when it kicks in |
| [04 GitHub App](docs/04-github-app.md) | Giving the crew its own GitHub identity, and protecting `main` |
| [05 Daily routine](docs/05-daily-routine.md) | Briefs, approvals, the schedule, discussions, the CTO, releases |
| [06 Notes and Obsidian](docs/06-notes-and-obsidian.md) | The project's memory, and the app to read it |
| [07 Optional extras](docs/07-optional-extras.md) | The Max plan, Copilot, Antigravity: what they'd add |
| [08 Safety](docs/08-safety.md) | What the crew can and can't do, and the limits of that |
| [09 Troubleshooting](docs/09-troubleshooting.md) | When something goes wrong |

## Licence

MIT (see [LICENSE](LICENSE)). The skills and tools the setup installs, listed in
[docs/03-skills.md](docs/03-skills.md), belong to their own authors and come under their own licences; the
setup fetches them from their public sources.
