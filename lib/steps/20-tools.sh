#!/bin/bash
# The crew's own tools, kept apart from anything else on the Mac:
#   - Python 3.12 managed by uv in ~/.software-factory/tools/py (never the Mac's or Homebrew's Python);
#   - graphify (code maps) as a uv tool in ~/.software-factory/tools;
#   - Node: the Mac's own when it is version 20 or newer, otherwise a private copy in ~/.software-factory/tools/node.
# Everything the crew runs puts ~/.software-factory/tools/bin first on its PATH; your own Terminal is not changed.
set -eu
. "$(cd "$(dirname "$0")/.." && pwd)/common.sh"
RUNNER="$(cd "$(dirname "$0")/../.." && pwd)"
BIN="$SF_TOOLS/bin"; mkdir -p "$BIN"
have uv || fail "uv is missing: run setup.sh first."

# Python
if [ -x "$SF_TOOLS/py/bin/python" ]; then ok "Python (the crew's own): $("$SF_TOOLS/py/bin/python" --version)"
else
  uv venv -q --python 3.12 --python-preference only-managed "$SF_TOOLS/py"
  ok "Python (the crew's own): $("$SF_TOOLS/py/bin/python" --version)"
fi
VIRTUAL_ENV="$SF_TOOLS/py" uv pip install -q -r "$RUNNER/lib/requirements.txt"
ln -sf "$SF_TOOLS/py/bin/python" "$BIN/sf-python"
ok "Python packages for the crew's scripts"

# graphify
export UV_TOOL_DIR="$SF_TOOLS/uv-tools" UV_TOOL_BIN_DIR="$BIN"
if [ -x "$BIN/graphify" ]; then ok "graphify (already installed)"
else uv tool install -q --python-preference only-managed graphifyy && ok "graphify"; fi

# Node
node_ok() { "$1" -e 'process.exit(parseInt(process.versions.node)>=20?0:1)' 2>/dev/null; }
if [ -x "$SF_TOOLS/node/bin/node" ]; then NODE_DIR="$SF_TOOLS/node/bin"; ok "Node (the crew's own copy)"
elif have node && node_ok "$(command -v node)"; then NODE_DIR="$(dirname "$(command -v node)")"; ok "Node $(node -v) (yours, left as it is)"
else
  arch="$(uname -m)"; [ "$arch" = x86_64 ] && arch=x64
  os=darwin; [ "$(uname -s)" = Linux ] && os=linux
  base="https://nodejs.org/dist/latest-v22.x"; tmp="$(mktemp -d)"
  file="$(curl -fsSL "$base/SHASUMS256.txt" | awk -v p="-$os-$arch.tar.gz" '$2 ~ p"$" {print $2; exit}')"
  [ -n "$file" ] || fail "Could not find a Node download for $os-$arch."
  curl -fsSL "$base/$file" -o "$tmp/$file"
  want="$(curl -fsSL "$base/SHASUMS256.txt" | awk -v f="$file" '$2==f {print $1}')"
  got="$(shasum -a 256 "$tmp/$file" 2>/dev/null || sha256sum "$tmp/$file")"; got="${got%% *}"
  [ "$want" = "$got" ] || fail "The Node download did not match its checksum; nothing was installed."
  mkdir -p "$SF_TOOLS/node" && tar -xzf "$tmp/$file" -C "$SF_TOOLS/node" --strip-components 1 && rm -rf "$tmp"
  NODE_DIR="$SF_TOOLS/node/bin"; ok "Node $("$NODE_DIR/node" -v) (the crew's own copy; yours was missing or older than 20)"
fi
for t in node npm npx; do ln -sf "$NODE_DIR/$t" "$BIN/$t"; done

for t in gh git jq uv claude; do have "$t" && ln -sf "$(command -v "$t")" "$BIN/$t"; done
echo "tools ready in $BIN"
