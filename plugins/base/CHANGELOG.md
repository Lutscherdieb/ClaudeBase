# Changelog

Entries are tagged `[plugin]` (machinery — arrives with the plugin update itself) or
`[seed:<region-id>]` (seeded-file regions — applied to existing projects via `/base:sync`).

This file ships inside the plugin so `/base:sync` can read it from the installed cache.

## [Unreleased]

## [0.2.0] — 2026-12-18

MINOR: one seed region rev and one new region. No migration notes: `/base:sync` applies both, and no existing Sub has to take a manual step.

- `[seed:doctrine-gates]` v1 (new region, inserted after `doctrine-verify`, before `tooling`): the front gate (preview-and-approve, escalate when simple turns complex), "audit findings are questions", and the instruction to read gitignored `.claude/preferences.local.md` before applying a working-style default (DOCTRINE.md §6–§7). Until now no seeded file mentioned that preferences file. A gate line a project already keeps in PROJECT.md stays where it says what is gate-worthy or what counts as approval there; a line that only says the gate "is on" now restates the region and can be reworded to a scope line (optional hand fix).
- `[seed:doctrine-header]` v3: when the generator of a committed file is not yours to fix, gitignore its output instead of committing it (DOCTRINE.md §6).
- `[plugin]` new-project Q9 writes only the gate's project scope into PROJECT.md; the gate itself comes from `BASE:doctrine-gates`. `/base:repo-setup` names that region as what makes sessions read the preferences file.
- `[plugin]` `/base:sync` derives where a new region goes from the seed's order (after the nearest preceding seed region the Sub has), so two new regions in one sync land in seed order; `migrations/0.1.0.md` step 2 is reworded to match.
- `[plugin]` `/base:repo-setup`: the alternative to proactive write-back is "name the lesson and ask first", not "only on request" — a preference changes how a session asks, not whether the write-back rule holds.
- `[plugin]` `/base:promote` names where the bump rules live (DESIGN.md §4 in the Base checkout).

## [0.1.2] — 2026-12-18

Pre-existing findings from the 2026-12-18 cold test. Nothing `/base:sync` owns changes: a sync afterwards only advances `last_synced_version`.

- `[plugin]` **Fix:** new-project no longer records a Q6 machine-local path in the committed manifest's `interview` block; the scaffold binds local paths into `references.local.json` and greps the new repo for machine paths before the first commit.
- `[plugin]` new-project Q9 is stated, not asked: the preview gate is the project default, and relaxing it is a personal preference (`/base:repo-setup` step 4). The repo-setup preference table no longer names new-project as a consumer.
- `[plugin]` new-project Q2 asks for direction notes (the `DIRECTION_NOTES` placeholder had no question); Q6 offers the in-repo location; registration is described once (scaffold-procedure step 6).
- `[plugin]` `check-base-version` no longer says the skills/hooks "are already current"; it points at `/base:doctor` for plugin staleness.
- `[plugin]` `/base:audit-framework` runs the release check before instantiating its templates.
- `[plugin]` Seeded-once text (outside every `BASE:` region, so new Subs only): the REFERENCES.md intro names `/base:doctor` and `/base:repo-setup` without check or step numbers; it had pointed at the wrong doctor check. Existing Subs keep the old wording, which is harmless.
- `[plugin]` Bump and migration rules have one home, DESIGN.md §4; `migrations/README.md` and sync's `region-rewrite.md` point there instead of restating them.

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
- `[seed:doctrine-docs]` ships at v2 in this first release: the region was revised once before it (2026-08-11), so no Sub ever held v1.
