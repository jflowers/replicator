#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(CDPATH="" cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

# shellcheck source=./.specify/scripts/bash/common.sh
source "$SCRIPT_DIR/common.sh"

# Exercise the script-location fallback regardless of the caller environment.
unset SPECIFY_INIT_DIR

find_specify_root() {
    return 1
}

# Fail only the lookup of the script directory. When that failure is masked,
# get_repo_root resolves "/../../.." and reports "/" as the repository root.
dirname() {
    printf '/nonexistent-speckit-script-dir\n'
}

if get_repo_root >/dev/null 2>&1; then
    printf 'expected get_repo_root to propagate script directory lookup failure\n' >&2
    exit 1
fi

unset -f dirname

if ! grep -Fxq '  - BASH_SHELLCHECK' "$REPO_ROOT/.mega-linter.yml"; then
    printf 'expected BASH_SHELLCHECK to remain enabled\n' >&2
    exit 1
fi

if grep -Eq '^(BASH_SHELLCHECK_(DISABLE|FILTER_REGEX_EXCLUDE)|SHELLCHECK_DISABLE)' "$REPO_ROOT/.mega-linter.yml"; then
    printf 'unexpected broad ShellCheck suppression or exclusion\n' >&2
    exit 1
fi
