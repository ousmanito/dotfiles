#!/usr/bin/env bash
# Deterministic initialization of a project-local agent harness.
# Creates missing files and links from templates; never overwrites existing content.

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")" && pwd)"
TEMPLATES_DIR="$(dirname -- "$SCRIPT_DIR")/templates"
MARKER='<!-- project-harness:'

COMMAND=""
MODE=""
ROOT="."
LEVEL=""
PROJECT_NAME=""
DRY_RUN=0
ADOPT_CLAUDE=0
PLANNING=0
CONTEXT_NAMES=()
CONTEXT_SOURCES=()
CONFLICTS=0
ISSUES=0

usage() {
  cat <<'EOF'
Usage:
  project-harness new   [--dir DIR] [--level LEVEL] [--name NAME] [--adopt-claude]
                    [--context NAME=PATH]... [--planning] [--dry-run]
  project-harness check [--dir DIR] [--level LEVEL]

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
  --context NAME=PATH
                   Link the external directory PATH as .agents/context/NAME and
                   route it in a new AGENTS.md (repeatable)
  --planning       Add .agents/planning/ (roadmap, backlog, plans)
  --dry-run        Show what new would change without writing
  -h, --help       Show this help

Exit status: 0 success, 1 conflicts or issues found, 2 usage error.
EOF
}

die() {
  echo "project-harness: $*" >&2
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

# add_context NAME=PATH — register an external context directory.
add_context() {
  local name="${1%%=*}" source="${1#*=}" existing
  [[ "$1" == *=* && -n "$source" ]] || die "invalid context: $1 (expected NAME=PATH)"
  [[ "$name" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || die "invalid context name: $name"
  for existing in "${CONTEXT_NAMES[@]}"; do
    [[ "$existing" != "$name" ]] || die "duplicate context name: $name"
  done
  # Not every shell expands the tilde in NAME=~/path.
  if [[ "$source" == "~/"* ]]; then source="$HOME/${source:2}"; fi
  [[ -d "$source" ]] || die "context source is not a directory: $source"
  CONTEXT_NAMES+=("$name")
  # Keep symlinks unresolved so the link follows a stable path such as ~/.config.
  CONTEXT_SOURCES+=("$(realpath -s -- "$source")")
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
      --context) (( $# > 1 )) || die "--context requires a value"; add_context "$2"; shift ;;
      --planning) PLANNING=1 ;;
      --dry-run) DRY_RUN=1 ;;
      -h|--help) usage; exit 0 ;;
      *) die "unknown option: $1 (see --help)" ;;
    esac
    shift
  done

  if [[ -n "$LEVEL" ]]; then
    level_rank "$LEVEL" >/dev/null || die "invalid level: $LEVEL (minimal | standard | advanced)"
  fi
  if [[ "$COMMAND" == check ]] && (( DRY_RUN || ADOPT_CLAUDE || PLANNING || ${#CONTEXT_NAMES[@]} || ${#PROJECT_NAME} )); then
    die "--dry-run, --adopt-claude, --context, --planning and --name apply to new only"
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
  PH_NAME="$PROJECT_NAME" PH_ROUTING="$TEMPLATES_DIR/routing/$LEVEL.md" \
  PH_PLANNING="$PLANNING" PH_PLANNING_TEMPLATE="$TEMPLATES_DIR/planning-section.md" \
  PH_CONTEXTS="${CONTEXT_NAMES[*]}" PH_CONTEXT_TEMPLATE="$TEMPLATES_DIR/additional-context.md" awk '
    BEGIN {
      name = ENVIRON["PH_NAME"]
      routing = ENVIRON["PH_ROUTING"]
      planning = ENVIRON["PH_PLANNING"]
      planning_template = ENVIRON["PH_PLANNING_TEMPLATE"]
      context_template = ENVIRON["PH_CONTEXT_TEMPLATE"]
      context_count = split(ENVIRON["PH_CONTEXTS"], contexts, " ")
    }
    $0 == "{{CONTEXT_ROUTING}}" {
      while ((getline line < routing) > 0) print line
      close(routing)
      next
    }
    $0 == "{{PLANNING}}" {
      if (planning != 1) next
      while ((getline line < planning_template) > 0) print line
      close(planning_template)
      print ""
      next
    }
    $0 == "{{ADDITIONAL_CONTEXT}}" {
      if (!context_count) next
      while ((getline line < context_template) > 0) {
        if (index(line, "{{CONTEXT_NAME}}") == 0) { print line; continue }
        # Lines naming a context are repeated for each one.
        for (c = 1; c <= context_count; c++) {
          row = line
          gsub(/[{][{]CONTEXT_NAME[}][}]/, contexts[c], row)
          print row
        }
      }
      close(context_template)
      print ""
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

# Links in .agents/context/ are additional contexts, available at any level.
has_project_context() {
  [[ -d "$ROOT/.agents/context" ]] || return 1
  [[ -n "$(find "$ROOT/.agents/context" -mindepth 1 -maxdepth 1 ! -type l ! -name .gitkeep -print -quit)" ]]
}

detect_level() {
  if [[ -d "$ROOT/.agents/standards" || -d "$ROOT/.agents/workflows" ]] || has_project_context; then
    echo advanced
  elif [[ -e "$ROOT/docs/architecture.md" || -e "$ROOT/docs/development.md" || -d "$ROOT/.agents/skills" ]]; then
    echo standard
  else
    echo minimal
  fi
}

# Planning is optional and independent of the level; check detects it.
uses_planning() {
  (( PLANNING )) || [[ -d "$ROOT/.agents/planning" ]] ||
    { [[ -f "$ROOT/AGENTS.md" ]] && grep -qF -- '.agents/planning/' "$ROOT/AGENTS.md"; }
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

report_planning() {
  [[ -f "$ROOT/AGENTS.md" ]] && uses_planning || return 0
  if ! grep -qF -- '.agents/planning/' "$ROOT/AGENTS.md"; then
    say "Unrouted:" ".agents/planning/ (add a Planning section to AGENTS.md)"
    if [[ "$MODE" == check ]]; then ISSUES=$((ISSUES + 1)); fi
  fi
}

report_markers() {
  local rel count
  for rel in AGENTS.md docs/architecture.md docs/development.md \
    .agents/planning/roadmap.md .agents/planning/backlog.md; do
    [[ -f "$ROOT/$rel" ]] || continue
    count="$(grep -cF -- "$MARKER" "$ROOT/$rel" || true)"
    if (( count > 0 )); then
      say "Unfilled:" "$rel ($count markers)"
      if [[ "$MODE" == check ]]; then ISSUES=$((ISSUES + 1)); fi
    fi
  done
  return 0
}

# Compare the linked contexts with those referenced in AGENTS.md.
report_contexts() {
  local agents="$ROOT/AGENTS.md" path name rel
  local names=("${CONTEXT_NAMES[@]}")

  for path in "$ROOT"/.agents/context/*; do
    [[ -L "$path" ]] || continue
    name="${path##*/}"
    if [[ ! -e "$path" ]]; then
      conflict ".agents/context/$name" "broken symlink to $(readlink -- "$path")"
    elif [[ -d "$path" && " ${names[*]} " != *" $name "* ]]; then
      names+=("$name")
    fi
  done

  [[ -f "$agents" ]] || return 0
  for name in "${names[@]}"; do
    rel=".agents/context/$name/"
    if ! grep -qF -- "$rel" "$agents"; then
      say "Unrouted:" "$rel (add it to the Additional Context table in AGENTS.md)"
      if [[ "$MODE" == check ]]; then ISSUES=$((ISSUES + 1)); fi
    fi
  done

  [[ "$MODE" == check ]] || return 0
  while IFS= read -r rel; do
    path="$ROOT/${rel%/}"
    if [[ ! -e "$path" && ! -L "$path" ]]; then missing "$rel (referenced in AGENTS.md)"; fi
  done < <(grep -oE '\.agents/context/[A-Za-z0-9][A-Za-z0-9._-]*/' "$agents" | sort -u)
}

apply_level() {
  local rank i
  rank="$(level_rank "$LEVEL")"

  ensure_entry_point

  for i in "${!CONTEXT_NAMES[@]}"; do
    ensure_link ".agents/context/${CONTEXT_NAMES[i]}" "${CONTEXT_SOURCES[i]}"
  done

  if uses_planning; then
    ensure_file .agents/planning/roadmap.md render_template planning/roadmap.md
    ensure_file .agents/planning/backlog.md render_template planning/backlog.md
    ensure_dir .agents/planning/plans
  fi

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
  report_contexts
  report_planning

  echo
  if (( CONFLICTS || ISSUES )); then
    echo "Found $CONFLICTS conflict(s) and $ISSUES issue(s)." >&2
    exit 1
  fi
  if [[ "$MODE" == check ]]; then
    echo "Harness check passed."
  else
    echo "${MODE^} complete. Fill the <!-- project-harness: ... --> markers with project-specific context."
  fi
}

main "$@"
