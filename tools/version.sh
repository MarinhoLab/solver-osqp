#!/usr/bin/env bash
# Compute the rolling project version: YY.MM.NNNN
#   YY.MM  : year.month of the current date (e.g. 26.11)
#   NNNN   : total commit count on HEAD (zero-padded). Monotonically
#            increasing within a month and independent of any human tag
#            maintenance; the YY.MM prefix resets the numbering at each
#            month boundary, so no monthly tag is required to keep the
#            version moving (a missing tag used to freeze every build at
#            YY.MM.00, which made debs of different content indistinguishable
#            to apt).
# The YY.MM tags remain the release convention for sas_py's
# setuptools-git-versioning (the raw tag name becomes the PyPI version);
# they simply no longer feed the deb version.
# Output: 26.11.0018
set -euo pipefail

# The commits of this repository, wherever the script is started from.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

YYMM="$(date +%y.%m)"

NN=0
if [ -e "${ROOT}/.git" ] && command -v git >/dev/null 2>&1; then
    # The last commits only: the count would be too low, and so would the version.
    if [ "$(git -C "${ROOT}" rev-parse --is-shallow-repository 2>/dev/null)" = "true" ]; then
        echo "ERROR: shallow clone - refusing to stamp a version that is too low (git fetch --unshallow)" >&2
        exit 1
    fi
    NN="$(git -C "${ROOT}" rev-list HEAD --count 2>/dev/null || echo 0)"
    if [ "${NN}" -eq 0 ]; then
        echo "ERROR: no commits visible - refusing to stamp a non-advancing version" >&2
        exit 1
    fi
else
    echo "ERROR: git or its history unavailable - refusing to stamp a non-advancing version" >&2
    exit 1
fi

printf '%s.%04d\n' "${YYMM}" "${NN:-0}"
