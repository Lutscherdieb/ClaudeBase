---
name: new-project
description: Create a new project repo ("Sub") from ClaudeBase - runs the setup interview (goal, non-goals, toolchain, verify method, external references, documentation contract) and scaffolds a tailored repo from the seed with a base-manifest, then registers it. Use on "/base:new-project", "new project", "create a project from Base", "start a new repo". For per-machine setup of an EXISTING Sub clone use /base:repo-setup instead.
---

# /base:new-project — interview + scaffold

Creates a Sub: a self-contained project repo carrying the seeded doctrine, a machine-readable `.claude/base-manifest.json`, and `.claude/settings.json` wiring back to the `base` plugin. The interview's whole point is that the repo comes out **trimmed to the project** — coherent goal, declared ground truths, a documentation contract — not a generic dump.

## Reference index

| File | Load when you're... |
|---|---|
| `references/interview.md` | running the interview — the full question set, defaults, and the answer→artifact mapping |
| `references/scaffold-procedure.md` | executing the scaffold — copy/substitute/git/register steps and the smoke test |

## Procedure

1. **Fresh plugin first.** Run `bash "${CLAUDE_PLUGIN_ROOT}/hooks/lib/release-check.sh"` before asking anything — it prints `installed=<v> latest=<v> status=<current|behind|ahead|unknown>`.
   - `behind` → **stop.** Relay the update steps the script prints on stderr, and have the skill re-invoked once the plugin is current. Never work around it by seeding from another checkout: the procedure you are reading is as stale as the seed.
   - `unknown` (the latest release could not be determined — the script header lists the causes) → say the check could not run, name the installed version, and continue only on the user's explicit OK.
   - `current` / `ahead` → continue.

   The seed, this procedure and the smoke test all come from the *installed* plugin (evidence: installed 0.0.3 while 0.1.0 had been out for 26 days — the seed about to be copied still carried the `enabledPlugins` array that Claude Code rejects, 2026-12-18).
2. **Target directory.** Ask where the new repo should live (suggest a sibling of existing projects if the parent dir is visible). Refuse to scaffold into a non-empty directory — list what's there and stop.
3. **Run the interview** per `references/interview.md`. Batch questions with AskUserQuestion (max 4 per call), every question shows a "(Recommended)" default. The user may say "all defaults" at any point — the interview is how they *change* defaults, not a prerequisite for sane behavior. Record every raw answer — machine-local values redacted, as interview.md's `INTERVIEW_JSON` note specifies; the manifest keeps them replayable. Q4 includes the **toolchain preflight** — it runs during the interview, so a missing tool is known before the preview.
4. **Preview before writing** (the front gate, DOCTRINE.md §7): print the derived PROJECT.md constitution summary, the toolchain with each tool's preflight result (found version or MISSING), the verify command with its evidence artifact and whether that file is committed or gitignored, the Q9 gate-scope line (this is the only place the user can correct it), the reference registry, the doc contract + doc_map, and the module flags — derived from what you'll actually write, not paraphrased from the user's words. Get an explicit OK; adjust per-item on feedback.
5. **Scaffold** per `references/scaffold-procedure.md` steps 1–5 (copy seed → substitute all placeholders → compute `region_state` hashes → git init + first commit → optional `gh repo create` → smoke-test the hooks).
6. **Register the Sub** in ClaudeBase's `registry/subs.json` — once, following scaffold-procedure step 6, which has the mechanics (row schema, direct commit + push, where the local path goes).
7. **Hand off**: print what to read (the Sub's README + PROJECT.md), list every smoke-test step that was **not exercised** with its reason (scaffold-procedure step 5) and every tool the Q4 preflight still reports MISSING, name `/base:repo-setup` for per-machine preferences (deliberately NOT part of this interview — personal vs. shared, DOCTRINE.md §6), and remind that the first session in the Sub should confirm the `base` plugin installed from the marketplace prompt.

## Rules

- Every placeholder in every seed template has exactly one source listed in `references/interview.md`'s mapping table — a placeholder left unfilled is a scaffold bug; `grep -rn '{{' <target>` must come back empty at the end (the procedure's own verification step).
- Names are the user's call: never invent the project name, always ask (Q1) — same for anything the interview marks ASK.
- An existing repo wanting to adopt Base is NOT this skill's job — that's the adoption path (`docs/ADOPTION.md` in the ClaudeBase repo); say so and stop rather than scaffolding into it.
