# 07 Optional extras

None of these is needed. The runner works on a Claude Pro subscription alone. These are worth knowing about
for later. Ask Claude (`bloom discuss`) to set one up when you want it.

## Claude Max

**What:** several times the usage of Pro, and more room for Opus.
**Why you might want it:** the crew building every day on a bigger project, longer CTO reviews, or you keep
hitting Pro's limit. **How:** upgrade at claude.ai; nothing in the runner changes. Raise `TICKETS_PER_RUN` in
`factory/config.env` afterwards.

## GitHub Copilot (a second reviewer, built in, off by default)

**What:** GitHub's own AI assistant. The runner already knows how to use it: switched on, every pull request
gets a second opinion from Copilot, posted as a comment, and the crew's reviewer weighs it before deciding.
**Why you might want it:** a reviewer built on a different company's models sees different things than
Claude does, and catches mistakes one reviewer misses. Very little setup.
**Cost:** a Copilot plan (GitHub has a free tier with limits and paid plans; check current prices).
**Trade-off:** an extra bill; each review adds a minute or two.
**To switch on:** in Terminal type `copilot`, then `/login` and follow the steps, then `/exit`. Then ask Claude
to "switch the second reviewer to Copilot" (it runs `45-reviewer.sh <project> copilot`).

**The free alternative** is a reviewer App ([04](04-github-app.md), "Optional: a reviewer App"): about 10 more
minutes of setup, no cost, and it makes approvals real on GitHub so reviewing can be fully automatic. Less
of a second *opinion* (it's still Claude), more of a stronger *process*. You can have both.

## Google Antigravity (`agy`), with Gemini models

**What:** Google's command-line coding agent, using Google's Gemini models.
**Why you might want it:** tasks that don't need Claude, run on a different allowance: market and competitor
research, long documents, a second reviewer. Spreads the work so your Claude allowance goes further.
**Cost:** a Google AI plan for heavier use (check what the free allowance covers today).
**Trade-off:** another tool to keep signed in, and its own safety settings to set up (shell access and no
`sudo`, like the crew's).

## Why they aren't on by default

Each extra is another account, another bill and another thing that can break or need a sign-in. The runner
starts with what you need to build properly, and you add an extra when there's a clear reason.
