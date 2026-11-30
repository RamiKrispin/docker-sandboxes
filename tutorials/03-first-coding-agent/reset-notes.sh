#!/usr/bin/env bash

set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
git -C "$script_dir" restore --source=HEAD --worktree -- project/editable-notes.md
printf 'Reset project/editable-notes.md\n'
