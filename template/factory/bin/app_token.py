"""The crew's GitHub identity: a short-lived token from the project's GitHub App.

    app_token.py token        print an installation token (cached for 50 minutes; GitHub's last 60)
    app_token.py check        check the App's key and ID, find its installation, list the repositories it can reach
    app_token.py whoami       print the App's bot login (for git commits), e.g. bloom-crew[bot]
    Add --as reviewer to any of them to use the optional reviewer App (REVIEWER_APP_* settings) instead.

Settings come from the environment (the project's factory/config.env, loaded by the project command):
GITHUB_APP_ID, GITHUB_APP_KEY (path to the .pem), GITHUB_APP_INSTALLATION_ID (found by `check` when empty),
SF_SECRETS_DIR (where the cache is kept).
Why an App: the crew then acts on GitHub as its own bot, with only the rights given to the App, only on the
repositories it is installed on. Your own account and its rights are never handed to an agent.
"""
import json
import os
import sys
import time
import urllib.error
import urllib.request

import jwt  # PyJWT, installed into the crew's own Python by lib/steps/20-tools.sh

API = os.environ.get("SF_GITHUB_API", "https://api.github.com")  # overridable only for tests


PREFIX = ""  # "REVIEWER_" with --as reviewer


def env(name, required=True):
    if name.startswith("GITHUB_APP_") and PREFIX:
        name = PREFIX + name[len("GITHUB_"):]  # GITHUB_APP_ID -> REVIEWER_APP_ID
    v = os.environ.get(name, "").strip()
    if required and not v:
        sys.exit(f"{name} is not set: finish the GitHub App step of the setup (docs/04-github-app.md).")
    return v


def call(method, path, token, kind="Bearer", body=None):
    req = urllib.request.Request(API + path, method=method, data=json.dumps(body).encode() if body else None)
    req.add_header("Authorization", f"{kind} {token}")
    req.add_header("Accept", "application/vnd.github+json")
    req.add_header("X-GitHub-Api-Version", "2022-11-28")
    req.add_header("User-Agent", "software-factory-runner")
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            return json.loads(r.read() or b"null")
    except urllib.error.HTTPError as e:
        sys.exit(f"GitHub said {e.code} to {method} {path}: {e.read().decode()[:300]}")


def app_jwt():
    key_path = os.path.expanduser(env("GITHUB_APP_KEY"))
    try:
        key = open(key_path).read()
    except OSError:
        sys.exit(f"Cannot read the App's private key at {key_path}.")
    now = int(time.time())
    return jwt.encode({"iat": now - 60, "exp": now + 540, "iss": env("GITHUB_APP_ID")}, key, algorithm="RS256")


def installation_id():
    iid = env("GITHUB_APP_INSTALLATION_ID", required=False)
    if iid:
        return iid
    inst = call("GET", "/app/installations", app_jwt())
    if not inst:
        sys.exit("The App is not installed anywhere yet: install it on your repositories (docs/04-github-app.md, step 4).")
    if len(inst) > 1:
        sys.exit("The App is installed in more than one place; set GITHUB_APP_INSTALLATION_ID to one of: "
                 + ", ".join(f"{i['id']} ({i['account']['login']})" for i in inst))
    return str(inst[0]["id"])


def token():
    cache = os.path.join(os.path.expanduser(env("SF_SECRETS_DIR")), f"gh-token-{env('GITHUB_APP_ID')}.json")
    try:
        c = json.load(open(cache))
        if c["until"] > time.time() + 300:
            return c["token"]
    except (OSError, ValueError, KeyError):
        pass
    t = call("POST", f"/app/installations/{installation_id()}/access_tokens", app_jwt())["token"]
    fd = os.open(cache, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "w") as f:
        json.dump({"token": t, "until": time.time() + 50 * 60}, f)
    return t


def main():
    global PREFIX
    args = sys.argv[1:]
    if "--as" in args:
        i = args.index("--as")
        if args[i + 1:i + 2] != ["reviewer"]:
            sys.exit("--as takes: reviewer")
        PREFIX = "REVIEWER_"
        del args[i:i + 2]
    cmd = args[0] if args else ""
    if cmd == "token":
        print(token())
    elif cmd == "whoami":
        app = call("GET", "/app", app_jwt())
        print(f"{app['slug']}[bot]")
    elif cmd == "check":
        app = call("GET", "/app", app_jwt())
        print(f"App: {app['name']} (id {app['id']}, bot {app['slug']}[bot])")
        perms = app.get("permissions", {})
        print("Rights: " + ", ".join(f"{k}={v}" for k, v in sorted(perms.items())))
        risky = [k for k in ("administration", "workflows", "secrets", "members", "organization_administration") if k in perms]
        if risky:
            print("WARNING: the App has rights it does not need: " + ", ".join(risky) + ". Remove them (docs/04-github-app.md).")
        iid = installation_id()
        print(f"Installation: {iid}")
        repos = call("GET", "/installation/repositories?per_page=100", token())["repositories"]
        print("Repositories it can reach: " + (", ".join(r["full_name"] for r in repos) or "none"))
    else:
        print(__doc__)
        sys.exit(2)


if __name__ == "__main__":
    main()
