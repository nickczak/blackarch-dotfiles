#!/usr/bin/env bash
# Symlink the BlackArch dotfiles in this repo into $HOME.
#
# Usage: ./install.sh [--dry-run]
#
# Config files are linked to the same relative path under $HOME, creating
# parent directories as needed. Docs, package lists and metadata are skipped.
# Files already in the way are moved to ~/.dotfiles-backup/<timestamp>/ first,
# and re-running is safe:
# links that already point here are left untouched.
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
dest="${HOME}"
dry_run=0
ts="$(date +%Y%m%d-%H%M%S)"
backup_dir="${dest}/.dotfiles-backup/${ts}"

# Repo housekeeping that must not be linked into $HOME.
skip=(.git .freebuff .gitignore README.md install.sh docs packages .metadata)

usage() {
  cat <<'EOF'
usage: ./install.sh [--dry-run]

Symlinks every file in this repository to the same path under $HOME,
creating parent directories as needed. Anything already in the way is
moved to ~/.dotfiles-backup/<timestamp>/ first.

  -n, --dry-run   show what would be linked without changing anything
  -h, --help      show this help
EOF
}

for arg in "$@"; do
  case "$arg" in
    -n|--dry-run) dry_run=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "install.sh: unknown argument: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

should_skip() {
  local name="$1" skipped
  for skipped in "${skip[@]}"; do
    [ "$name" = "$skipped" ] && return 0
  done
  return 1
}

link_file() {
  local src="$1"
  local rel="$2"
  local path="$dest/$rel"

  if [ -L "$path" ] && [ "$(readlink -f -- "$path")" = "$(readlink -f -- "$src")" ]; then
    printf 'ok      %s\n' "$rel"
    return
  fi

  if [ "$dry_run" -eq 1 ]; then
    printf 'would   %s -> %s\n' "$rel" "$src"
    return
  fi

  mkdir -p -- "$(dirname -- "$path")"
  if [ -e "$path" ] || [ -L "$path" ]; then
    mkdir -p -- "$(dirname -- "$backup_dir/$rel")"
    mv -- "$path" "$backup_dir/$rel"
    printf 'backup  %s -> ~/.dotfiles-backup/%s/%s\n' "$rel" "$ts" "$rel"
  fi
  ln -s -- "$src" "$path"
  printf 'link    %s -> %s\n' "$rel" "$src"
}

while IFS= read -r -d '' top; do
  name="$(basename -- "$top")"
  if should_skip "$name"; then
    continue
  fi
  if [ -d "$top" ] && [ ! -L "$top" ]; then
    while IFS= read -r -d '' file; do
      link_file "$file" "${file#"$repo_dir"/}"
    done < <(find "$top" -type f -print0 | sort -z)
  else
    link_file "$top" "$name"
  fi
done < <(find "$repo_dir" -mindepth 1 -maxdepth 1 -print0 | sort -z)

if [ "$dry_run" -eq 1 ]; then
  echo "dry run: nothing was changed"
else
  echo "done: log out and back in (or restart your session) to pick up the new configs"
fi
