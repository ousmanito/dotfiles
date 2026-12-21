#!/usr/bin/env bash
# Deterministic initialization of a project-local agent harness.
# Creates missing files and links from templates; never overwrites existing content.

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")" && pwd)"
TEMPLATES_DIR="$(dirname -- "$SCRIPT_DIR")/templates"
MARKER='<!-- dev-harness:'

COMMAND=""
MODE=""
ROOT="."
LEVEL=""
PROJECT_NAME=""
DRY_RUN=0
ADOPT_CLAUDE=0
CONFLICTS=0
ISSUES=0

usage() {
  cat <<'EOF'
Usage:
  dev-harness new   [--dir DIR] [--level LEVEL] [--name NAME] [--adopt-claude] [--dry-run]
  dev-harness check [--dir DIR] [--level LEVEL]

Commands:
  new     Create the missing harness resources for LEVEL. Existing files are
          never overwritten. Re-run with a higher level to upgrade.
  check   Report missing or conflicting resources, resources absent from the
          AGENTS.md routing table, and unfilled template markers.

Options:
  --dir DIR        Project directory (default: current directory)
  --level LEVEL    minimal | standard | advanced
                   (new: default minimal; check: default detected)
  --name NAME      Project name written to AGENTS.md (default: directory name)
  --adopt-claude   Move an existing regular CLAUDE.md to AGENTS.md, then link it
  --dry-run        Show what new would change without writing
  -h, --help       Show this help

Exit status: 0 success, 1 conflicts or issues found, 2 usage error.
EOF
}

die() {
  echo "dev-harness: $*" >&2
  exit 2
}

level_rank() {
  case "$1" in
    minimal) echo 1 ;;
    standard) echo 2 ;;
    advanced) echo 3 ;;
    *) return 1 ;;
  esac
}

parse_args() {
  (( $# )) || { usage >&2; exit 2; }
  case "$1" in
    new|check) COMMAND="$1" ;;
    -h|--help|help) usage; exit 0 ;;
    *) die "unknown command: $1 (see --help)" ;;
  esac
  shift

  while (( $# )); do
    case "$1" in
      --dir) (( $# > 1 )) || die "--dir requires a value"; ROOT="$2"; shift ;;
      --level) (( $# > 1 )) || die "--level requires a value"; LEVEL="$2"; shift ;;
      --name) (( $# > 1 )) || die "--name requires a value"; PROJECT_NAME="$2"; shift ;;
      --adopt-claude) ADOPT_CLAUDE=1 ;;
      --dry-run) DRY_RUN=1 ;;
      -h|--help) usage; exit 0 ;;
      *) die "unknown option: $1 (see --help)" ;;
    esac
    shift
  done

  if [[ -n "$LEVEL" ]]; then
    level_rank "$LEVEL" >/dev/null || die "invalid level: $LEVEL (minimal | standard | advanced)"
  fi
  if [[ "$COMMAND" == check ]] && (( DRY_RUN || ADOPT_CLAUDE || ${#PROJECT_NAME} )); then
    die "--dry-run, --adopt-claude and --name apply to new only"
  fi

  if [[ "$COMMAND" == check ]]; then
    MODE=check
  elif (( DRY_RUN )); then
    MODE=dry-run
  else
    MODE=new
  fi
}

say() {
  printf '%-14s %s\n' "$1" "$2"
}

conflict() {
  say "Conflict:" "$1 ($2)"
  CONFLICTS=$((CONFLICTS + 1))
}

missing() {
  say "Missing:" "$1"
  ISSUES=$((ISSUES + 1))
}

# Render before writing so a failed render leaves nothing behind.
write_file() {
  local path="$1" content
  shift
  content="$("$@")" || return 1
  mkdir -p "$(dirname -- "$path")"
  printf '%s\n' "$content" >"$path"
}

# ensure_file REL RENDER_COMMAND...
ensure_file() {
  local rel="$1" path="$ROOT/$1"
  shift
  if [[ -L "$path" && ! -e "$path" ]]; then
    conflict "$rel" "broken symlink"
  elif [[ -f "$path" ]]; then
    say "Exists:" "$rel"
  elif [[ -e "$path" ]]; then
    conflict "$rel" "exists and is not a regular file"
  elif [[ "$MODE" == check ]]; then
    missing "$rel"
  elif [[ "$MODE" == dry-run ]]; then
    say "Would create:" "$rel"
  else
    write_file "$path" "$@"
    say "Created:" "$rel"
  fi
}

# ensure_dir REL — empty directories get a .gitkeep so Git tracks them.
ensure_dir() {
  local rel="$1" path="$ROOT/$1"
  if [[ -d "$path" ]]; then
    say "Exists:" "$rel/"
  elif [[ -e "$path" || -L "$path" ]]; then
    conflict "$rel" "exists and is not a directory"
  elif [[ "$MODE" == check ]]; then
    missing "$rel/"
  elif [[ "$MODE" == dry-run ]]; then
    say "Would create:" "$rel/"
  else
    mkdir -p "$path"
    : >"$path/.gitkeep"
    say "Created:" "$rel/"
  fi
}

# ensure_link REL TARGET — TARGET is relative to the link's directory.
ensure_link() {
  local rel="$1" target="$2" path="$ROOT/$1"
  if [[ -L "$path" && "$(readlink -- "$path")" == "$target" ]]; then
    say "Exists:" "$rel -> $target"
  elif [[ -e "$path" || -L "$path" ]]; then
    conflict "$rel" "exists and is not a link to $target"
  elif [[ "$MODE" == check ]]; then
    missing "$rel -> $target"
  elif [[ "$MODE" == dry-run ]]; then
    say "Would link:" "$rel -> $target"
  else
    mkdir -p "$(dirname -- "$path")"
    ln -s -- "$target" "$path"
    say "Linked:" "$rel -> $target"
  fi
}

render_template() {
  cat -- "$TEMPLATES_DIR/$1"
}

render_agents() {
  # Values pass through ENVIRON because awk -v would interpret backslash escapes.
  DH_NAME="$PROJECT_NAME" DH_ROUTING="$TEMPLATES_DIR/routing/$LEVEL.md" awk '
    BEGIN { name = ENVIRON["DH_NAME"]; routing = ENVIRON["DH_ROUTING"] }
    $0 == "{{CONTEXT_ROUTING}}" {
      while ((getline line < routing) > 0) print line
      close(routing)
      next
    }
    {
      out = ""
      rest = $0
      while ((i = index(rest, "{{PROJECT_NAME}}")) > 0) {
        out = out substr(rest, 1, i - 1) name
        rest = substr(rest, i + 16)
      }
      print out rest
    }
  ' "$TEMPLATES_DIR/AGENTS.md"
}

# AGENTS.md is the single source; CLAUDE.md links to it.
ensure_entry_point() {
  local agents="$ROOT/AGENTS.md" claude="$ROOT/CLAUDE.md"

  if [[ -f "$claude" && ! -L "$claude" && ! -e "$agents" && ! -L "$agents" ]]; then
    if [[ "$MODE" == new ]] && (( ADOPT_CLAUDE )); then
      mv -- "$claude" "$agents"
      say "Moved:" "CLAUDE.md -> AGENTS.md"
    elif [[ "$MODE" == dry-run ]] && (( ADOPT_CLAUDE )); then
      say "Would move:" "CLAUDE.md -> AGENTS.md"
      say "Would link:" "CLAUDE.md -> AGENTS.md"
      return
    else
      conflict "CLAUDE.md" "regular file and no AGENTS.md; use new --adopt-claude to make AGENTS.md the source"
      return
    fi
  fi

  ensure_file AGENTS.md render_agents
  ensure_link CLAUDE.md AGENTS.md
}

detect_level() {
  if [[ -d "$ROOT/.agents/context" || -d "$ROOT/.agents/standards" || -d "$ROOT/.agents/workflows" ]]; then
    echo advanced
  elif [[ -e "$ROOT/docs/architecture.md" || -e "$ROOT/docs/development.md" || -d "$ROOT/.agents/skills" ]]; then
    echo standard
  else
    echo minimal
  fi
}

# Resources that must appear in the AGENTS.md routing table for a level.
routed_resources() {
  local rank
  rank="$(level_rank "$LEVEL")"
  (( rank >= 2 )) && printf '%s\n' docs/architecture.md docs/development.md .agents/skills/
  (( rank >= 3 )) && printf '%s\n' .agents/context/ .agents/standards/ .agents/workflows/
  return 0
}

report_routing() {
  local agents="$ROOT/AGENTS.md" resource
  [[ -f "$agents" ]] || return 0
  while IFS= read -r resource; do
    if ! grep -qF -- "\`$resource\`" "$agents"; then
      say "Unrouted:" "$resource (add it to the Context Routing table in AGENTS.md)"
      if [[ "$MODE" == check ]]; then ISSUES=$((ISSUES + 1)); fi
    fi
  done < <(routed_resources)
}

report_markers() {
  local rel count
  for rel in AGENTS.md docs/architecture.md docs/development.md; do
    [[ -f "$ROOT/$rel" ]] || continue
    count="$(grep -cF -- "$MARKER" "$ROOT/$rel" || true)"
    if (( count > 0 )); then
      say "Unfilled:" "$rel ($count markers)"
      if [[ "$MODE" == check ]]; then ISSUES=$((ISSUES + 1)); fi
    fi
  done
  return 0
}

apply_level() {
  local rank
  rank="$(level_rank "$LEVEL")"

  ensure_entry_point

  if (( rank >= 2 )); then
    ensure_file docs/architecture.md render_template docs/architecture.md
    ensure_file docs/development.md render_template docs/development.md
    ensure_dir .agents/skills
    # Claude Code discovers project skills in .claude/skills; other agents use .agents/skills.
    ensure_link .claude/skills ../.agents/skills
  fi

  if (( rank >= 3 )); then
    ensure_dir .agents/context
    ensure_dir .agents/standards
    ensure_dir .agents/workflows
  fi
}

prepare_root() {
  if [[ -d "$ROOT" ]]; then
    ROOT="$(cd -- "$ROOT" && pwd)"
  elif [[ -e "$ROOT" ]]; then
    die "not a directory: $ROOT"
  elif [[ "$MODE" == check ]]; then
    die "directory does not exist: $ROOT"
  elif [[ "$MODE" == dry-run ]]; then
    ROOT="$(realpath -m -- "$ROOT")"
    say "Would create:" "$ROOT/"
  else
    mkdir -p -- "$ROOT"
    ROOT="$(cd -- "$ROOT" && pwd)"
    say "Created:" "$ROOT/"
  fi

  [[ -n "$PROJECT_NAME" ]] || PROJECT_NAME="$(basename -- "$ROOT")"
  if [[ -z "$LEVEL" ]]; then
    if [[ "$MODE" == check ]]; then LEVEL="$(detect_level)"; else LEVEL=minimal; fi
  fi
}

main() {
  parse_args "$@"
  [[ -d "$TEMPLATES_DIR" ]] || die "templates not found: $TEMPLATES_DIR"
  prepare_root

  echo "Project: $ROOT"
  echo "Level:   $LEVEL ($MODE)"
  echo

  apply_level
  report_routing
  report_markers

  echo
  if (( CONFLICTS || ISSUES )); then
    echo "Found $CONFLICTS conflict(s) and $ISSUES issue(s)." >&2
    exit 1
  fi
  if [[ "$MODE" == check ]]; then
    echo "Harness check passed."
  else
    echo "${MODE^} complete. Fill the <!-- dev-harness: ... --> markers with project-specific context."
  fi
}

main "$@"
