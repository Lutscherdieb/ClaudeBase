---
name: repo-setup
description: Per-machine bootstrap for an EXISTING ClaudeBase Sub checkout - detects actual machine state, preflights the tools the hooks and skills assume (git, bash, python3, optionally gh/jq, plus the project's declared toolchain), binds declared external references to this machine's local paths (references.local.json), and runs the one-time personal-preferences questionnaire into gitignored .claude/preferences.local.md. Also owns the worktree-per-session concurrency procedure. Use on "/base:repo-setup", "set up this repo", "new machine", "new device", "change my preferences", "parallel session", "concurrent session", "worktree". For creating a BRAND-NEW project use /base:new-project instead.
---

# /base:repo-setup — per-machine bootstrap

A *process* skill: a session on a new machine must not silently inherit another machine's git assumptions, tool availability, local reference paths, or one person's working-style preferences as universal defaults. Run once per machine/checkout; re-run only to change something.

**Ground truth here is what's actually on this machine right now** — check by running the command (`git remote -v`, `python3 --version`), never by trusting carry-over or user self-report. A tool/platform finding this skill doesn't cover gets figured out empirically and written back into this file in the same session.

## Reference index

| File | Load when you're... |
|---|---|
| `references/concurrent-sessions.md` | a second Claude Code session might run against this checkout — the worktree isolation + gated merge-back procedure |

## Step 1 — detect current state

Summarize as a short checklist, not command dumps: is this a git repo (remote? clean? branch?); does `.claude/base-manifest.json` exist (if not: this isn't a Sub — route to `/base:new-project` or the adoption path and stop); does `.claude/preferences.local.md` exist (if yes: read it back, ask only what to change, skip to Step 4); is the `base` plugin actually installed from the marketplace (vs. running dev-mode)?

## Step 2 — tool preflight

| Tool | Needed for | If missing |
|---|---|---|
| `git` + `bash` | every hook (bash scripts diffing git state) | required — on Windows this means Git Bash (ships with Git for Windows) |
| `python3` | `lib/manifest.py` — the one manifest parser | **without it these hooks are dormant**: protect-references, check-doc-freshness, check-verify, regen-auto-regions (doctor names this too). Install python3; there is no fallback parser by design (one parser, DESIGN.md §5) |
| `gh` (optional) | promote-PRs, repo creation | manual fallback: push a branch + open the PR in the browser |
| `jq` (optional) | nicer hook JSON emission | sed fallback built into every hook; nothing breaks |
| manifest `toolchain` entries | the project's own build/verify | check each (`<tool> --version`); missing ones block the verify gate, say so plainly. `/base:new-project` Q4 runs this same check at declaration time — a fresh clone on another machine still needs it here |

## Step 3 — bind reference paths

For every REFERENCES.md entry with `local: true`: ask where that reference lives **on this machine**, verify the path exists and looks right (spot-check a known file), and write `{"<id>": "<absolute path>"}` into `references.local.json` **at the repo root**, using the platform-native form (`C:\Users\me\spec` on Windows, not the Git Bash `/c/Users/me/spec` — both resolve now, but the native form is what every other tool shows you) (gitignored; the hooks look only there — a copy under `.claude/` is silently ignored). Then re-derive the manifest's `readonly_refs` mirror from REFERENCES.md's frontmatter blocks and report any drift. An unbound local reference means protect-references can't guard it and the routing table dead-ends — bind them all or record explicitly which are unavailable here.

Also record where the local ClaudeBase checkout lives on this machine, if there is one, into gitignored `.claude/base.local.json` (`{"base_checkout": "<absolute path>"}`) — `/base:promote` looks there before falling back to `gh repo clone`.

## Step 4 — personal preferences questionnaire

Working-style preferences, not correctness rules (those stay as strict as written, for everyone). Personal, gitignored `.claude/preferences.local.md`; **absence = every Recommended default applies** — the questionnaire is how a user *changes* defaults, not a prerequisite. Ask via AskUserQuestion, Recommended option first, never auto-picked:

1. **Preview-and-approve gate** — "Show the derived design/spec and wait for an explicit OK before writing any new feature (Recommended)" vs. "implement, then show me."
2. **Naming check-ins** — "Always ask before inventing a user-facing name/identifier (Recommended)" vs. "pick something reasonable."
3. **Proactive write-back** — "Write learnings back into docs/skills/log unprompted after a task lands (Recommended)" vs. "name the lesson and ask me before writing it back." Either way the lesson is never dropped silently: a preference changes how and when a session asks, not whether the write-back rule holds (DOCTRINE.md §6).
4. **Post-verify behavior** — "Leave the app/server/game running after a clean verify so I can test manually (Recommended)" vs. "shut it down."
5. **Concurrent-session workflow** (only if git mode ≥ local-git) — "Isolate a second session into its own worktree+branch with a gated merge-back (Recommended)" vs. "always edit the main tree." Only kicks in on a real concurrency signal; solo sessions unaffected.

```markdown
# Personal session preferences (local, gitignored — not shared)

- preview_gate: on | off
- ask_before_naming: on | off
- proactive_writeback: on | off
- post_verify_behavior: leave-running | shut-down
- session_git_workflow: worktree-gated | off
```

Sessions learn that this file exists from the seeded CLAUDE.md `BASE:doctrine-gates` region, which tells them to read it before applying a working-style default. A Sub whose CLAUDE.md lacks that region (seeded before Base 0.2.0 and not yet synced) reads none of these — `/base:sync` adds it.

| Preference | Consumed by |
|---|---|
| `preview_gate` | the front gate (`BASE:doctrine-gates`) in every feature-writing session of this Sub. Not `/base:new-project`: its preview is unconditional, and no preferences file exists before the repo does |
| `ask_before_naming` | any session inventing user-facing names in this Sub |
| `proactive_writeback` | the write-back standing task (seeded CLAUDE.md doctrine-writeback) |
| `post_verify_behavior` | verify runs in Sub sessions |
| `session_git_workflow` | `references/concurrent-sessions.md` |

## Step 5 — wrap-up

Confirm `.claude/preferences.local.md` and `references.local.json` are gitignored (the seed's .gitignore already covers both — verify, don't re-add). Run `/base:doctor` as the closing check and hand its status to the user.
