# Changelog

Entries are tagged `[plugin]` (machinery — arrives with the plugin update itself) or
`[seed:<region-id>]` (seeded-file regions — applied to existing projects via `/base:sync`).

This file ships inside the plugin so `/base:sync` can read it from the installed cache.

## [Unreleased]

## [0.1.1] — 2026-12-18

Five gaps found while scaffolding a Sub with `/base:new-project` on 2026-12-18. Plugin-internal only: no seed region changes, no `/base:sync` needed.

- `[plugin]` **Fix:** `/base:new-project` now stops before the interview when the installed plugin is behind the latest Base release (new step 1; later steps renumbered). New helper `hooks/lib/release-check.sh` compares the installed version with the highest `v<semver>` tag; `/base:doctor` check 2 reports the same comparison and `/base:sync` step 1 stops on it; the helper prints the update steps (a marketplace refresh alone does not update an installed plugin). The check exists only from this release on: update every machine by hand once. The installed plugin had stayed at 0.0.3 for 26 days after 0.1.0 and nothing noticed.
- `[plugin]` new-project Q4 preflights every declared tool (`<tool> --version`) and the machinery's own tools during the interview and shows the result in the preview. A Node toolchain had been accepted on a machine with neither `node` nor `npm`.
- `[plugin]` new-project Q5 asks whether the evidence artifact is committed; a raw tool report with machine paths is gitignored instead (a Vitest JSON report carries absolute paths; rule added to DOCTRINE.md §6, seed excerpt unchanged).
- `[plugin]` new-project Q3 gains the `game` profile; the profile names what the project is, not the technology it runs on.
- `[plugin]` Scaffold smoke test: step 5c binds Q6's local paths first and runs only for a path-bound reference; a sub-step that cannot run is reported as "not exercised" in the hand-off instead of counting as passed; step 5a spells out the full `manifest.py` call.

## [0.1.0] — 2026-11-22

MINOR: seed region revs plus a new region. Migration notes: `migrations/0.1.0.md` (divergence cleanup, harvested log entries). Harvested from the CardGenerator, ForgeModding and DixitGenerator learning logs on 2026-11-22.

- `[seed:settings.json]` **Fix:** `enabledPlugins` is now an object map (`{"base@claudebase": true}`). The array form made Claude Code reject the whole settings file, so the plugin was never enabled from project settings (hit by 3/3 Subs). `/base:sync` converts an existing array into the object form (region-rewrite.md, JSON key-path ownership). A hook-suite case now asserts the shape.
- `[seed:doctrine-verify]` v2: a check counts as evidence only after it has been seen to fail. Derive the checked list from the source of truth, strip comments, and prove the check with a planted positive and a planted negative (DOCTRINE.md §4; 6 lessons across 3 Subs).
- `[seed:doctrine-header]` v2: committed generator output prints repo-relative paths, and tracked files are grepped for machine paths before a push (DOCTRINE.md §6).
- `[seed:tooling]` v1 (new region, inserted after doctrine-verify): never send backslash or multi-line script payloads through a shell heredoc; write a file instead (DOCTRINE.md §8; 4 applications across 2 Subs).
- `[plugin]` new-project scaffold smoke test asserts `enabledPlugins` is an object; promote's base-map gains a route for silently failing tooling (DOCTRINE.md §8 + `BASE:tooling`).

## [0.0.3] — 2026-08-11

- `[plugin]` new-project interview Q5 now requires the verify command to actually write its evidence artifact (promoted from Wordfreq).

- `[plugin]` Initial machinery: 8 skills (new-project, repo-setup, sync, promote, doc-audit, audit-framework, skill-author, doctor); 8 shell hooks plus the inline commit-brevity prompt hook (9 wired entries) and the shared `hooks/lib`; hook regression suite.
- `[seed:*]` Initial seed: CLAUDE.md (5 doctrine regions), PROJECT.md constitution, REFERENCES.md ground-truth registry, README (footer region), .gitignore, docs/ARCHITECTURE.md, .claude/settings.json, .claude/base-manifest.json, .claude/learning-log.md.
