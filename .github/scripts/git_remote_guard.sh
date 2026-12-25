#!/usr/bin/env bash
# Allow-listed git remotes only (playbook R-063). Fails if any remote URL points
# anywhere other than github.com/ParishSynthMind. Usage:
#   git_remote_guard.sh [REPO_DIR] [EXTRA_URL ...]
# EXTRA_URL is checked too (the pre-push hook passes the push target URL).
set -u
dir="${1:-.}"; [ $# -gt 0 ] && shift
ok='^(https://([^/@]+@)?github\.com/ParishSynthMind/[A-Za-z0-9._-]+|git@github\.com:ParishSynthMind/[A-Za-z0-9._-]+|ssh://git@github\.com(:22)?/ParishSynthMind/[A-Za-z0-9._-]+)(/)?$'
urls="$(git -C "$dir" remote -v 2>/dev/null | awk '{print $2}' | sort -u)"
bad=0
for u in $urls "$@"; do
  [ -n "$u" ] || continue
  if ! printf '%s\n' "$u" | grep -Eiq "$ok"; then
    echo "git_remote_guard: BLOCKED, remote not on the allow-list (github.com/ParishSynthMind only): $u" >&2
    bad=1
  fi
done
exit $bad
