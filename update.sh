#!/usr/bin/env bash
# Pull updates to already-installed dotfiles. Existing dotfiles are symlinks
# into this repository, so their contents update as soon as Git updates here.
# This intentionally does not run install.sh or add links for new files.
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if ! git -C "$repo_dir" diff --quiet || ! git -C "$repo_dir" diff --cached --quiet; then
    printf 'Uncommitted changes in %s; commit or stash them before updating.\n' "$repo_dir" >&2
    exit 1
fi

git -C "$repo_dir" pull --ff-only
printf 'Updated existing dotfiles. New files were not installed.\n'
