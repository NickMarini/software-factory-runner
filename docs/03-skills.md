# 03 Skills

A **skill** is a short set of expert instructions Claude loads when a task calls for it: "how to write a good
ticket", "how to build test-first", "how to judge a design". You don't have to remember them. Claude picks
the right one by itself, and you can also ask for one by name (type `/` in Claude to see the list).

The setup installs these for your project only (in your project folder's settings), from their authors'
public GitHub repositories. They become available the next time Claude starts in your project folder.

## The crew's own skills (come with the runner)

| Skill | What it does | When |
|---|---|---|
| `kickoff` | Interviews you about the project and writes the notes, then moves into planning | `bloom kickoff` |
| `plan-session` | Current state, roll-out stages, tickets you put in order, the next brief | `bloom plan` |
| `design-review` | Real screens, 2-4 mock-ups per question, decisions written down, design tickets | `bloom design` |
| `run-day` | The daily run's routine (you never call it; the schedule does) | `bloom run` |
| `factory-setup` | Part 2 of the setup | the setup |

## Matt Pocock's skills (mattpocock/skills)

Engineering habits from a well-known TypeScript teacher. The ones you'll notice most:

| Skill | What it does |
|---|---|
| `grill-me`, `grill-with-docs` | Claude interviews you one question at a time until it really understands (the kickoff uses this) |
| `to-spec`, `to-tickets` | Turns a conversation into a written spec, then into small tickets |
| `triage` | Sorts incoming bugs and requests: real or not, how urgent, what next |
| `tdd` | Build test-first: a failing test, then the code that makes it pass |
| `diagnosing-bugs` | A careful way to find the real cause of a bug |
| `code-review`, `pr` | Reviewing changes and writing good pull requests |
| `prototype`, `research` | Quick throwaway experiments; looking things up properly |
| `retro` | A look back: what went well, what to change |
| `handoff`, `teach` | Passing work on cleanly; explaining something step by step |

## Anthropic's skills (anthropics/skills)

From the makers of Claude. **Document skills** let the crew read and write Word, Excel, PowerPoint and PDF
files (handy when you point it at a spec or a spreadsheet). **Example skills** include `frontend-design`
(screens that don't look generic), `webapp-testing` (checking a web app in a browser) and `skill-creator`
(making your own skills later).

## Karpathy's rules (andrej-karpathy-skills)

A short set of rules against the most common mistakes AI coders make: changing too much at once, guessing
instead of reading, over-engineering. Always on, quietly.

## Graphify (Graphify-Labs/graphify)

Draws a **map of your code**: the parts, what calls what, where things live. The crew reads the map first
and then opens only the files it needs, which makes it faster, cheaper and less likely to miss something.
The map is redrawn after every run (no AI usage). Your notes' `Architecture` page is kept in step with it.

## Context7 (upstash/context7)

Fetches the **current documentation** of the libraries your project uses, so the crew doesn't write code for
an old version of something.

## Impeccable and Taste (pbakaus/impeccable, Leonxlnx/taste-skill)

Design know-how: a vocabulary for critiquing screens, checks for the patterns that make AI-built apps look
generic, and art direction. The designer and the design review use them.

## Humanizer (blader/humanizer)

Edits text so it doesn't read like it came from an AI: useful for anything your users read (website copy,
emails, app text).

## Playwright browser (microsoft/playwright-mcp)

Lets the crew open your app in a real browser, click through it and take screenshots at phone and desktop
sizes. Used for checking changes, design reviews and before-and-after pictures on pull requests.

## A word on trust

These come from their authors' public repositories and update from there. They are widely used, but they
are other people's work: the crew's safety rules (see [08 Safety](08-safety.md)) apply whatever a skill says.
