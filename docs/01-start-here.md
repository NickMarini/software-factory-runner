# 01 Start here

## What you need

- **A Mac** (Apple silicon or Intel) with about 10 GB free, and your Mac password (once, for installing tools).
- **A GitHub account**, with the repositories for your project (or you create them during the setup).
- **A Claude subscription.** The setup starts by helping you choose and buy one, because Claude itself runs
  most of the setup with you. **Pro** is the place to start; **Max** gives several times more usage if you
  want the crew building every day on a bigger project. You can switch any time. Your call.
- **About an hour**, the first time. You can stop at any step and run the setup again: it carries on.

## Part 1: the setup script (about 20 minutes)

Run `bash ~/Downloads/software-factory-runner-main/setup.sh` in Terminal. It asks, in this order:

1. **Your Claude subscription.** If you don't have one, it opens the page to get one and waits.
2. **Your project's name.** It becomes your command: a project called "Bloom" gives you `bloom discuss`,
   `bloom plan` and so on.
3. **Your project's folder.** The folder your project *lives in*, not a repository itself. Your repositories,
   your notes and the crew's files all go inside it. If your code is already on the Mac, give the folder
   that contains it. If the folder doesn't exist yet, it asks before creating it; if it does, it shows the
   repositories it found there so you can check it's the right one.
4. **Mac tools.** Apple's Command Line Tools (which include git), Homebrew (the usual way to install tools
   on a Mac), GitHub's `gh` tool and `uv` (a Python manager). Anything you already have is left alone.
   You type your Mac password here, once. The agents never get it.
5. **GitHub, as you.** A browser window opens to sign you in. This is for fetching the runner and for things
   only an owner can do; the crew gets its own identity later (part 2).
6. **Claude Code**, Anthropic's command-line app, and a **key for scheduled runs**: the crew's daily runs
   happen while you're away, so they need a key that uses your subscription without you signing in. You
   copy it from the screen and paste it back; it's kept in a private folder the agents can't read.

Then Claude opens in your project folder.

## Part 2: with Claude (about 40 minutes)

Claude talks you through the rest, one step at a time, and shows a checklist so you know where you are:

1. **Your repositories:** which ones this project uses, and which is the main one.
2. **The crew's own tools:** its own Python (and Node if needed), kept apart from anything else on your Mac.
3. **The crew's GitHub App** (about 10 minutes in your browser): its own GitHub identity, with only the
   rights it needs, on only your project's repositories. And protecting `main`, so nothing goes live
   without you. See [04 GitHub App](04-github-app.md).
4. **Getting the repositories ready:** a `release` branch (the test version), the crew's labels, a code map.
5. **Skills:** the crew's toolbox. See [03 Skills](03-skills.md).
6. **Notes and Obsidian:** the project's memory, and an app to read it. See [06](06-notes-and-obsidian.md).
7. **The schedule:** which days, what time, how much per run.

At the end, Claude asks you to type `/exit` and then your project's **kickoff**.

## Your first day: the kickoff

Type `bloom kickoff` (with your project's name). Claude interviews you about the project: what it is, who
it's for, what exists, where it's going, how it goes live. One question at a time; you can answer, say
"you decide", or point it at a document, a website or the code. It writes everything into your notes.
When it knows enough, it moves into planning: where things stand, the roll-out stages, and the first
tickets, which you put in order. It finishes by raising your first **brief**.

## Your first week

- **Each day:** open the brief on GitHub (the email or the GitHub app on your phone), read it, and add the
  label `approved`. The run builds at the set time and posts a summary on the brief.
- **Questions for you** arrive as issues labelled `needs-you`. Answer in a comment, then add the label
  `answered`. The next run picks it up.
- **When you want to talk:** `bloom discuss`.
- **End of the week:** try the test version, then approve the release pull request to put it live.
  See [05 Daily routine](05-daily-routine.md).

Type your project's command on its own (`bloom`) at any time for the list of commands.
