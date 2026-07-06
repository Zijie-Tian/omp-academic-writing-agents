#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./install.sh --scope user|project [options]

Options:
  --scope user|project   Install globally under ~/.omp/agent or into <project>/.omp
  --project PATH         Project directory for --scope project (default: current directory)
  --dry-run              Print planned copies without writing
  --force                Overwrite existing files
  -h, --help             Show this help

Examples:
  ./install.sh --scope user
  ./install.sh --scope project --project /path/to/paper
  ./install.sh --scope project --dry-run
EOF
}

SCOPE=""
PROJECT_DIR="$PWD"
DRY_RUN=0
FORCE=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    --scope)
      if [ "$#" -lt 2 ]; then echo "Missing value for --scope" >&2; exit 2; fi
      SCOPE="$2"; shift 2 ;;
    --project)
      if [ "$#" -lt 2 ]; then echo "Missing value for --project" >&2; exit 2; fi
      PROJECT_DIR="$2"; shift 2 ;;
    --dry-run)
      DRY_RUN=1; shift ;;
    --force)
      FORCE=1; shift ;;
    -h|--help)
      usage; exit 0 ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 2 ;;
  esac
done

case "$SCOPE" in
  user)
    TARGET_ROOT="$HOME/.omp/agent" ;;
  project)
    TARGET_ROOT="$PROJECT_DIR/.omp" ;;
  "")
    echo "Missing --scope user|project" >&2
    usage >&2
    exit 2 ;;
  *)
    echo "Invalid --scope: $SCOPE" >&2
    usage >&2
    exit 2 ;;
esac

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
PAYLOAD_DIR="$SCRIPT_DIR/payload"

if [ ! -d "$PAYLOAD_DIR" ]; then
  echo "Payload directory not found: $PAYLOAD_DIR" >&2
  exit 1
fi

copy_file() {
  src="$1"
  dest="$2"
  rel="${dest#$TARGET_ROOT/}"

  if [ "$DRY_RUN" -eq 1 ]; then
    if [ -e "$dest" ] && [ "$FORCE" -ne 1 ]; then
      printf '[dry-run] skip existing %s\n' "$rel"
    else
      printf '[dry-run] copy %s\n' "$rel"
    fi
    return
  fi

  mkdir -p "$(dirname -- "$dest")"

  if [ -e "$dest" ] && [ "$FORCE" -ne 1 ]; then
    printf '[skip] existing %s (use --force to overwrite)\n' "$rel"
    return
  fi

  cp "$src" "$dest"
  printf '[copy] %s\n' "$rel"
}

copy_tree() {
  subdir="$1"
  src_root="$PAYLOAD_DIR/$subdir"
  [ -d "$src_root" ] || return 0

  find "$src_root" -type f | while IFS= read -r src; do
    rel="${src#$src_root/}"
    dest="$TARGET_ROOT/$subdir/$rel"
    copy_file "$src" "$dest"
  done
}

printf 'OMP Academic Writing Agents installer\n'
printf 'Scope: %s\n' "$SCOPE"
printf 'Target: %s\n' "$TARGET_ROOT"
if [ "$DRY_RUN" -eq 1 ]; then printf 'Mode: dry-run\n'; fi
if [ "$FORCE" -eq 1 ]; then printf 'Overwrite: enabled\n'; fi

copy_tree commands
copy_tree skills
copy_tree agents
if [ -f "$PAYLOAD_DIR/WATCHDOG.yml" ]; then
  copy_file "$PAYLOAD_DIR/WATCHDOG.yml" "$TARGET_ROOT/WATCHDOG.yml"
fi

if [ "$DRY_RUN" -eq 1 ]; then
  printf 'Dry run complete. No files were written.\n'
else
  printf 'Install complete. Restart OMP or open a new session to refresh slash commands.\n'
fi
