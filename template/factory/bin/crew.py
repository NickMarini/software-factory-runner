"""The crew's bookkeeping on GitHub: the planner, the daily brief (your approval gate) and the briefing.

    crew.py plan [--days N]                  print the plan: which ready tickets each coming run day builds
    crew.py brief raise <YYYY-MM-DD>         raise (or refresh) that day's [BRIEF-<date>] issue, assigned to you
    crew.py brief gate <YYYY-MM-DD>          JSON {state: approved|rejected|pending|missing, url, notes}
    crew.py brief close <YYYY-MM-DD> <text>  comment on that day's brief and close it
    crew.py context <out.md>                 write today's briefing for a run or a discussion
    crew.py next-run-day <YYYY-MM-DD>        the next day the schedule runs after that date
    crew.py labels                           create the crew's labels in every repository (safe to repeat)

It reads factory/config.env's values from the environment (the project command loads them) and talks to GitHub
through `gh`, which the project command points at the crew's GitHub App token.

How the plan is made (the feature roll-out idea):
  1. Milestones are the roll-out stages, in order of their due date (e.g. "MVP", then "Beta", then one milestone
     per feature). An earlier stage's tickets always come first; a ticket with no milestone comes last.
  2. Inside a stage: priority (P1, P2, P3; none counts as P2), then fixes before features, then oldest first.
  3. A ticket waits until every issue named in a "Blocked by #12" line in its body is closed.
  4. Only tickets labelled `ready` are built. Tickets labelled `needs-you`, `blocked` or `epic` never are.
  5. Each run day builds at most TICKETS_PER_RUN tickets.
"""
import datetime as dt
import json
import os
import re
import subprocess
import sys

E = os.environ
REPOS = E.get("REPOS", "").split()
HOME_REPO = E.get("HOME_REPO") or (REPOS[0] if REPOS else "")
OWNER = E.get("OWNER_LOGIN", "")
NAME = E.get("NAME", "Project")
PER_RUN = int(E.get("TICKETS_PER_RUN", "3") or 3)
RUN_DAYS = E.get("RUN_DAYS", "1-5")  # ISO weekdays: 1 = Monday ... 7 = Sunday; "1-5" or "1,3,5"

LABELS = {  # name: (colour, description)
    "ready": ("0e8a16", "Agreed and clear: the crew may build it"),
    "needs-you": ("d93f0b", "Waiting for the owner: a question, a decision or a task only a person can do"),
    "answered": ("1d76db", "The owner answered: the next run picks it up"),
    "blocked": ("b60205", "Cannot be built yet (see the issue)"),
    "epic": ("5319e7", "A group of tickets; never built itself"),
    "P1": ("b60205", "Priority 1: first"), "P2": ("fbca04", "Priority 2"), "P3": ("c2e0c6", "Priority 3: when there is room"),
    "feature": ("a2eeef", "New behaviour"), "fix": ("d73a4a", "Something is broken"),
    "chore": ("ededed", "Upkeep: dependencies, tidying, tooling"), "design": ("f9d0c4", "Comes from a design review"),
    "docs": ("0075ca", "Documentation"),
    "brief": ("c5def5", "The day's plan: label it approved or rejected"),
    "approved": ("0e8a16", "The owner approved it"), "rejected": ("b60205", "The owner rejected it"),
    "on-release": ("bfdadc", "Merged into release; reaches main with the next release"),
}


def gh(*args, parse=True):
    r = subprocess.run(["gh", *args], capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError(f"gh {' '.join(args[:3])}: {r.stderr.strip()[:300]}")
    return json.loads(r.stdout or "null") if parse else r.stdout


def run_days():
    days = set()
    for part in RUN_DAYS.split(","):
        a, _, b = part.partition("-")
        days.update(range(int(a), int(b or a) + 1))
    return days


def next_run_day(d):
    days = run_days() or {1, 2, 3, 4, 5}
    d += dt.timedelta(days=1)
    while d.isoweekday() not in days:
        d += dt.timedelta(days=1)
    return d


def open_issues(repo):
    return gh("issue", "list", "-R", repo, "--state", "open", "--limit", "500",
              "--json", "number,title,labels,milestone,body,createdAt,url,assignees")


def milestones(repo):
    ms = gh("api", f"repos/{repo}/milestones?state=open&per_page=100")
    return {m["title"]: (m.get("due_on") or "9999") for m in ms}


BLOCKED = re.compile(r"blocked by:?\s*((?:[\w.-]+/[\w.-]+)?#\d+(?:\s*,\s*(?:[\w.-]+/[\w.-]+)?#\d+)*)", re.I)


def blockers(repo, body):
    out = []
    for m in BLOCKED.finditer(body or ""):
        for ref in re.findall(r"([\w.-]+/[\w.-]+)?#(\d+)", m.group(1)):
            out.append((ref[0] or repo, int(ref[1])))
    return out


def plan(days=5):
    tickets, open_keys = [], set()
    for repo in REPOS:
        ms = milestones(repo)
        for i in open_issues(repo):
            labels = {l["name"] for l in i["labels"]}
            open_keys.add((repo, i["number"]))
            if "ready" not in labels or labels & {"needs-you", "blocked", "epic", "brief", "on-release"}:
                continue
            m = (i.get("milestone") or {}).get("title")
            pr = next((int(p[1]) for p in ("P1", "P2", "P3") if p in labels), 2)
            tickets.append({
                "repo": repo, "number": i["number"], "title": i["title"], "url": i["url"],
                "milestone": m or "(no milestone)", "order": (ms.get(m, "9999") if m else "9999z", pr,
                                                              0 if "fix" in labels else 1, i["createdAt"]),
                "blocked_by": blockers(repo, i["body"]),
            })
    tickets.sort(key=lambda t: t["order"])
    day, out, done = dt.date.today(), [], set()
    if day.isoweekday() not in run_days():
        day = next_run_day(day)
    for _ in range(days):
        todays = []
        for t in tickets:
            if len(todays) >= PER_RUN or (t["repo"], t["number"]) in done:
                continue
            waiting = [b for b in t["blocked_by"] if b in open_keys and b not in done]
            if waiting:
                continue
            todays.append(t)
        for t in todays:
            done.add((t["repo"], t["number"]))
        out.append({"day": day.isoformat(), "tickets": todays})
        day = next_run_day(day)
    rest = [t for t in tickets if (t["repo"], t["number"]) not in done]
    return out, rest


def plan_md(days=5, skip=0):
    out, rest = plan(days)
    lines = []
    for d in out[skip:]:
        lines.append(f"**{d['day']}**" + ("" if d["tickets"] else ": nothing ready"))
        for t in d["tickets"]:
            lines.append(f"- [{t['title']}]({t['url']}) ({t['milestone']})")
    if rest:
        lines.append(f"\nLater: {len(rest)} more ready ticket(s).")
    return "\n".join(lines)


def find_brief(day):
    title = f"[BRIEF-{day}]"
    found = gh("issue", "list", "-R", HOME_REPO, "--state", "all", "--label", "brief", "--search", f'"{title}" in:title',
               "--json", "number,title,state,url,labels")
    return next((i for i in found if i["title"].startswith(title)), None)


def needs_you():
    rows = []
    for repo in REPOS:
        for i in gh("issue", "list", "-R", repo, "--state", "open", "--label", "needs-you", "--json", "title,url,labels"):
            ans = any(l["name"] == "answered" for l in i["labels"])
            rows.append(f"- [{i['title']}]({i['url']})" + (" (answered: the run picks it up)" if ans else ""))
    return rows


def brief_raise(day):
    body = "\n".join([
        f"# {NAME}: the plan for {day}",
        "",
        "**Your part:** add the label `approved` to let this run go ahead, or `rejected` to skip it. Anything you",
        "write in a comment before the run starts is passed to the crew as an instruction for that day.",
        "",
        "## What the run will build",
        plan_md(1),
        "",
        "## Waiting for you",
        "\n".join(needs_you()) or "Nothing.",
        "",
        "## The days after",
        plan_md(5, skip=1),
        "",
        "_Raised by the crew. The run only starts once you have labelled this issue `approved`._",
    ])
    existing = find_brief(day)
    if existing and existing["state"] == "OPEN":
        gh("issue", "edit", str(existing["number"]), "-R", HOME_REPO, "--body", body, parse=False)
        print(existing["url"])
    else:
        args = ["issue", "create", "-R", HOME_REPO, "--title", f"[BRIEF-{day}] {NAME}: plan for {day}",
                "--label", "brief", "--body", body]
        if OWNER:
            args += ["--assignee", OWNER]
        print(gh(*args, parse=False).strip())


def label_actor(number, label):
    """Who last added `label` to the issue: only the owner's approval counts, never the crew's."""
    events = gh("api", f"repos/{HOME_REPO}/issues/{number}/events?per_page=100")
    who = None
    for e in events:
        if e.get("event") == "labeled" and e.get("label", {}).get("name") == label:
            who = (e.get("actor") or {}).get("login")
    return who


def brief_gate(day):
    b = find_brief(day)
    if not b:
        return {"state": "missing"}
    labels = {l["name"] for l in b["labels"]}
    state = "pending"
    for lab in ("rejected", "approved"):
        if lab in labels and (not OWNER or label_actor(b["number"], lab) == OWNER):
            state = lab
            break
    comments = gh("issue", "view", str(b["number"]), "-R", HOME_REPO, "--json", "comments")["comments"]
    notes = [c["body"] for c in comments if not OWNER or c["author"]["login"] == OWNER]
    return {"state": state, "url": b["url"], "number": b["number"], "notes": notes}


def brief_close(day, text):
    b = find_brief(day)
    if not b:
        return
    gh("issue", "comment", str(b["number"]), "-R", HOME_REPO, "--body", text, parse=False)
    if b["state"] == "OPEN":
        gh("issue", "close", str(b["number"]), "-R", HOME_REPO, parse=False)


def context(path):
    today = dt.date.today().isoformat()
    parts = [f"# {NAME} briefing, {today}", ""]

    def section(name, fn):
        try:
            parts.extend([f"## {name}", fn(), ""])
        except Exception as e:  # a section that fails says so; the rest still helps
            parts.extend([f"## {name}", f"(could not read: {e})", ""])

    section("Today's plan", lambda: plan_md(1))
    section("Waiting for the owner", lambda: "\n".join(needs_you()) or "Nothing.")

    def prs():
        rows = []
        for repo in REPOS:
            for p in gh("pr", "list", "-R", repo, "--json", "number,title,url,baseRefName,isDraft,reviewDecision"):
                rows.append(f"- [{p['title']}]({p['url']}) into {p['baseRefName']}"
                            f"{' (draft)' if p['isDraft'] else ''}{' ' + p['reviewDecision'].lower() if p['reviewDecision'] else ''}")
        return "\n".join(rows) or "None."
    section("Open pull requests", prs)

    def release():
        rows = []
        for repo in REPOS:
            try:
                c = gh("api", f"repos/{repo}/compare/main...release")
                rows.append(f"- {repo}: release is {c['ahead_by']} commit(s) ahead of main")
            except RuntimeError:
                rows.append(f"- {repo}: no release branch yet")
        return "\n".join(rows)
    section("Release branches", release)

    log = os.path.join(E.get("WORKSPACE", "."), "notes", "Log.md")
    section("Last log entries", lambda: "\n".join(open(log).read().strip().splitlines()[2:7]) if os.path.exists(log) else "None yet.")
    with open(path, "w") as f:
        f.write("\n".join(parts))
    print(path)


def labels():
    for repo in REPOS:
        have = {l["name"] for l in gh("label", "list", "-R", repo, "--limit", "200", "--json", "name")}
        for name, (colour, desc) in LABELS.items():
            if name not in have:
                gh("label", "create", name, "-R", repo, "--color", colour, "--description", desc, parse=False)
        print(f"labels ready in {repo}")


def main():
    a = sys.argv[1:]
    if not a:
        sys.exit(__doc__)
    if a[0] == "plan":
        print(plan_md(int(a[2]) if len(a) > 2 and a[1] == "--days" else 5))
    elif a[0] == "brief" and len(a) >= 3:
        day = a[2]
        if a[1] == "raise":
            brief_raise(day)
        elif a[1] == "gate":
            print(json.dumps(brief_gate(day)))
        elif a[1] == "close":
            brief_close(day, a[3] if len(a) > 3 else "Closed by the crew.")
        else:
            sys.exit(__doc__)
    elif a[0] == "context" and len(a) > 1:
        context(a[1])
    elif a[0] == "next-run-day" and len(a) > 1:
        print(next_run_day(dt.date.fromisoformat(a[1])).isoformat())
    elif a[0] == "labels":
        labels()
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
