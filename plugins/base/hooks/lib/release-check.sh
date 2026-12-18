#!/bin/bash
# lib/release-check.sh — is the INSTALLED base plugin behind the latest release?
#
# Rule backstopped: never generate from a stale plugin — everything a skill
# reads through ${CLAUDE_PLUGIN_ROOT} is exactly as old as the installed
# plugin. The rule, its rationale and the list of callers live in
# docs/DESIGN.md §4 (forward pipe).
#
# Not a hook (nothing wires it, it needs the network) — a helper that skills
# call on demand.
#
# Usage:  bash release-check.sh [<repo-url-or-path>]
#   Default repo: "homepage" from the installed plugin.json (derived, never
#   hardcoded here). The argument overrides it (the regression suite).
#   plugin.json's "homepage" is therefore load-bearing: it must stay a URL
#   `git ls-remote` can read, or every check degrades to "unknown".
# Output: exactly one line on stdout
#   installed=<semver|unknown> latest=<semver|unknown> status=<current|behind|ahead|unknown>
#   On "behind" the update steps follow on STDERR. This script is their one
#   home: callers relay them instead of restating them.
# Exit:   0 current or ahead - 1 behind - 2 unknown (offline, no git, no
#         release tag, unreadable plugin.json or no homepage in it).
#         "unknown" is a finding the caller names to the user, never a pass.
# Blind spot: the check exists only from the release that first ships it — a
# machine on an older plugin gets no signal until it is updated by hand once.
#
# "Latest release" = the highest vX.Y.Z tag on the repo (base-release tags
# every version). Pre-release and non-semver tags are not releases and are
# skipped. The maximum is picked with cb_version_lt, never by sort order:
# a lexical sort ranks v0.2.0 above v0.10.0.
set -uo pipefail
LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CB_LIB_DIR="$LIB_DIR"
. "$LIB_DIR/common.sh"

plugin_json="$LIB_DIR/../../.claude-plugin/plugin.json"
grab() { # grab <key> — flat string field of plugin.json
  grep -o "\"$1\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" "$plugin_json" 2>/dev/null | head -1 | sed -E 's/.*"([^"]*)"$/\1/'
}

installed="$(grab version)"
repo="${1:-$(grab homepage)}"

finish() { # finish <latest> <status> <exit-code>
  printf 'installed=%s latest=%s status=%s\n' "${installed:-unknown}" "$1" "$2"
  exit "$3"
}

[ -n "$installed" ] && [ -n "$repo" ] || finish unknown unknown 2
command -v git >/dev/null 2>&1 || finish unknown unknown 2

# GIT_TERMINAL_PROMPT=0: a private or mistyped repo must fail, not sit at a
# credential prompt. timeout (when present): a dead network must not hang the
# calling skill. The ${limit[@]+...} form keeps an EMPTY array legal under
# `set -u` on bash 3.2 (stock macOS, which also ships no timeout).
# Probe timeout by running it: on Windows a PATH that lists system32 first
# resolves `timeout` to timeout.exe, which rejects this syntax and would turn
# every check into "unknown" (cold-test finding, 2026-12-18).
limit=()
timeout 5 true >/dev/null 2>&1 && limit=(timeout 30)
tags="$(GIT_TERMINAL_PROMPT=0 ${limit[@]+"${limit[@]}"} git ls-remote --tags --refs "$repo" 'v*' 2>/dev/null | tr -d '\r')" \
  || finish unknown unknown 2

latest=""
while IFS= read -r line; do
  t="${line##*refs/tags/v}"
  printf '%s' "$t" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' || continue
  if [ -z "$latest" ] || cb_version_lt "$latest" "$t"; then
    latest="$t"
  fi
done <<< "$tags"
[ -n "$latest" ] || finish unknown unknown 2

if cb_version_lt "$installed" "$latest"; then
  # Refreshing the marketplace listing alone leaves an installed plugin at its
  # version, and auto-update is off by default for third-party marketplaces
  # (Claude Code docs, "Install and manage plugins", read 2026-12-18).
  cat >&2 <<STEPS
The installed base plugin (v$installed) is behind the latest Base release (v$latest). Update it, then start over:
  terminal:   claude plugin marketplace update claudebase
              claude plugin update base@claudebase
  in session: /plugin marketplace update claudebase, then /plugin > Installed > Update now
  VS Code:    /plugins > Marketplaces > refresh; if the version does not move, use the terminal form
  then:       /reload-plugins, or start a new session
Refreshing the marketplace alone does not update the plugin. Auto-update is off by default
for third-party marketplaces (toggle: /plugin > Marketplaces).
STEPS
  finish "$latest" behind 1
fi
cb_version_lt "$latest" "$installed" && finish "$latest" ahead 0
finish "$latest" current 0
