# Shared helpers for setup.sh and the step scripts. macOS ships bash 3.2, so nothing newer is used here.

SF_HOME="${SF_HOME:-$HOME/.software-factory}"     # one per Mac: the runner, the tools, the secrets
SF_RUNNER="$SF_HOME/runner"                        # this repository, cloned
SF_SECRETS="$SF_HOME/secrets"                      # keys; mode 700, files 600; agents are denied reading it
SF_TOOLS="$SF_HOME/tools"                          # the factory's own Python, Node and command-line tools
SF_PROJECTS="$SF_HOME/projects"                    # <slug>.env: where each project's workspace is

if [ -t 1 ]; then B=$'\033[1m'; D=$'\033[2m'; G=$'\033[32m'; Y=$'\033[33m'; R=$'\033[31m'; N=$'\033[0m'
else B=; D=; G=; Y=; R=; N=; fi

say()   { printf '%s\n' "$*"; }
title() { printf '\n%s== %s ==%s\n\n' "$B" "$*" "$N"; }
ok()    { printf '%s✔%s %s\n' "$G" "$N" "$*"; }
warn()  { printf '%s!%s %s\n' "$Y" "$N" "$*"; }
fail()  { printf '%s✘ %s%s\n' "$R" "$*" "$N" >&2; exit 1; }
why()   { printf '%s  Why: %s%s\n' "$D" "$*" "$N"; }

# ask "question" "default" -> answer on stdout
ask() {
  local a
  if [ -n "${2:-}" ]; then printf '%s%s%s [%s]: ' "$B" "$1" "$N" "$2" >&2; else printf '%s%s%s: ' "$B" "$1" "$N" >&2; fi
  IFS= read -r a </dev/tty || a=""
  printf '%s' "${a:-${2:-}}"
}

# confirm "question" -> 0 for yes
confirm() {
  local a
  printf '%s%s%s [y/n]: ' "$B" "$1" "$N" >&2
  while IFS= read -r a </dev/tty; do
    case "$a" in [Yy]*) return 0 ;; [Nn]*) return 1 ;; esac
    printf 'Please type y or n: ' >&2
  done
  return 1
}

pause_for() { printf '%s%s%s  (press Return when done) ' "$B" "$1" "$N" >&2; IFS= read -r _ </dev/tty; }

# A project's short name: lower case, letters, digits and dashes, starting with a letter.
slugify() {
  { printf '%s' "$1" | iconv -f UTF-8 -t ASCII//TRANSLIT 2>/dev/null || printf '%s' "$1"; } \
    | LC_ALL=C tr '[:upper:]' '[:lower:]' | LC_ALL=C sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//; s/^([0-9])/p\1/' | cut -c1-24 | sed -E 's/-+$//'
}

have() { command -v "$1" >/dev/null 2>&1; }

# Load one project's settings: $1 = slug, or the workspace's factory/config.env when run inside one.
load_project() {
  local cfg=""
  if [ -n "${1:-}" ] && [ -f "$SF_PROJECTS/$1.env" ]; then
    # shellcheck disable=SC1090
    . "$SF_PROJECTS/$1.env"; cfg="$WORKSPACE/factory/config.env"
  elif [ -f "./factory/config.env" ]; then cfg="./factory/config.env"
  fi
  [ -n "$cfg" ] && [ -f "$cfg" ] || fail "No project found${1:+ called '$1'}. Run setup.sh first."
  # shellcheck disable=SC1090
  . "$cfg"
}

# Write KEY="value" into a config file, replacing the line when the key is already there.
set_config() {
  local file="$1" key="$2" val="$3" tmp
  tmp="$(mktemp)"
  if [ -f "$file" ] && grep -q "^$key=" "$file"; then
    awk -v k="$key" -v v="$val" 'BEGIN{FS=OFS="="} $1==k {print k "=\"" v "\""; next} {print}' "$file" >"$tmp"
  else
    { [ -f "$file" ] && cat "$file"; printf '%s="%s"\n' "$key" "$val"; } >"$tmp"
  fi
  mv "$tmp" "$file"
}
