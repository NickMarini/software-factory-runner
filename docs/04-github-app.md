# 04 The crew's GitHub App, and protecting `main`

## Why

If the crew used your own GitHub sign-in, it could do anything you can: delete repositories, change
settings, read every repository you have, act in every organisation you belong to. A mistake (or a
misleading instruction hidden in a web page it read) could do real damage under your name.

A **GitHub App** is a separate identity, a bot (it shows as `yourapp[bot]`), with:

- **only the rights you tick**: read and write code, issues and pull requests; nothing else;
- **only on the repositories you choose**: your project's, not your others;
- **keys that last an hour**: the crew makes a fresh one each time from a private key kept on your Mac.

So every action the crew takes on GitHub is visibly the bot's, limited to this project, and you can switch
it off in one click (uninstall the App).

Claude walks you through this during the setup. These are the same steps, to follow or to check.

## 1. Create the App (5 minutes)

1. On GitHub, click your picture (top right), then **Settings**. At the bottom of the left menu,
   **Developer settings**, then **GitHub Apps**, then **New GitHub App**.
2. **GitHub App name:** something unique like `bloom-crew-yourname` (it becomes the bot's name).
3. **Homepage URL:** your main repository's address, e.g. `https://github.com/you/bloom`.
4. **Webhook:** untick **Active**. The crew doesn't need GitHub to call it.
5. **Repository permissions**: set exactly these, and leave every other one on **No access**:

   | Permission | Set to | Why |
   |---|---|---|
   | Contents | Read and write | read the code, push ticket branches |
   | Issues | Read and write | tickets, briefs, questions for you |
   | Pull requests | Read and write | open, review and merge pull requests into `release` |
   | Commit statuses | Read and write | record check results on a commit |
   | Checks | Read-only | see whether automated checks passed |
   | Actions | Read-only | see automated check runs |
   | Metadata | Read-only | (GitHub sets this itself) |

   Leave **Administration**, **Workflows**, **Secrets**, **Environments** and everything under
   **Organization** and **Account permissions** on **No access**. Without *Workflows*, the crew can't change
   your automated pipelines; without *Administration*, it can't change settings or branch rules.
6. **Where can this GitHub App be installed?** **Only on this account.**
7. Click **Create GitHub App**. Note the **App ID** near the top: you'll give it to Claude (it isn't secret).

## 2. Make its private key

On the App's page, scroll to **Private keys** and click **Generate a private key**. A `.pem` file downloads.
**Don't open it, email it or paste it anywhere.** The setup moves it from Downloads into
`~/.software-factory/secrets/`, readable only by you, which the agents are not allowed to read.

## 3. Install it on your project's repositories

In the App's left menu: **Install App**, then **Install** next to your account. Choose
**Only select repositories** and pick this project's repositories. Click **Install**.

Then tell Claude the App ID. It runs the check, which shows the App's rights and the repositories it can
reach, and warns if it has more rights than it needs.

## 4. Protect `main`

This makes GitHub itself refuse to let anyone, the crew included, change `main` except through a pull
request that you have approved. Do it on each repository:

1. The repository, then **Settings**, then **Rules**, then **Rulesets**, then **New ruleset**, then
   **New branch ruleset**.
2. **Name:** `Protect main`. **Enforcement status:** **Active**.
3. **Target branches:** **Add target**, then **Include default branch**.
4. Tick **Restrict deletions** and **Block force pushes**.
5. Tick **Require a pull request before merging**, and set **Required approvals** to **1**. Tick
   **Dismiss stale pull request approvals when new commits are pushed**.
6. Leave the **Bypass list** empty. Click **Create**.

Now a release pull request needs your approval before it can be merged, and the crew can't approve its own.

**About private repositories and GitHub's free plan:** GitHub only enforces rulesets on *private*
repositories for paid accounts (GitHub Pro, about $4 a month for one person). On a free account the
ruleset is saved but not enforced. Without it, the crew is still told never to push to `main` and is
blocked from doing so on your Mac (see [08 Safety](08-safety.md)), but GitHub itself isn't checking.
Whether that's worth $4 a month is your call; for anything with real users, it's recommended.

## Optional: a reviewer App (free, about 10 more minutes)

The crew's reviewer checks every pull request. But GitHub won't let a bot approve a pull request it opened
itself, so on its own the reviewer can only *comment* its verdict, and the crew's release captain checks that
comment before merging. A second App, the **reviewer bot**, can give **real GitHub approvals**. Then:

- GitHub records every approval properly, against the exact version that was checked;
- you can make the test version (`release`) require an approval, so GitHub itself refuses unreviewed work;
- merging into `release` can happen automatically as soon as the reviewer approves.

**To make it**, repeat steps 1 to 3 above with these differences:

- **Name:** e.g. `bloom-reviewer-yourname`.
- **Repository permissions:** only **Pull requests: Read and write**, **Contents: Read-only**, **Checks: Read-only**
  (Metadata is set by GitHub). Everything else **No access**: the reviewer reads and reviews, nothing more.
- Generate its private key and install it on the same repositories.

Then give Claude the reviewer App's ID; it runs `45-reviewer.sh <project> app <id>`, which files the key and
checks it is a separate App.

**To make `release` require an approval** (optional, after the reviewer App works): a second ruleset as in
step 4, named `Protect release`, with **Target branches**, **Add target**, **Include by pattern**, `release`;
tick **Restrict deletions**, **Block force pushes** and **Require a pull request before merging** with
**Required approvals** `1`. (The same note about private repositories and paid plans applies.)

The other way to strengthen reviews is GitHub Copilot as a second opinion: a paid plan, very little setup.
See [07 Optional extras](07-optional-extras.md). You can change your choice later; ask Claude.

## Switching it off

On GitHub: **Settings**, then **Applications**, then **Installed GitHub Apps**, then your App, then
**Uninstall** (or **Suspend**). The crew loses all access to your repositories at once. (Do the same
for the reviewer App if you made one.)
