---
name: enders-game
description: End-of-session checkpoint for the Theos workspace, triggered by the literal phrase "enders game". Double-checks every repo (theos-playbook, theos-registry, residoro) for uncommitted or unpushed work, sanity-checks that memory isn't pointing at stale facts, makes sure anything learned this session that matters to a tracer bullet is captured in that tracer bullet's own doc — not memory — before the session ends, and tears down any dev servers or claude-in-chrome tabs left running from this session's testing. Reports findings and asks before committing or pushing anything.
---

## What this does

A session's state lives in three places: the working tree (uncommitted edits), local commits
(not yet pushed), and the Registry docs (whether they still accurately describe what's true).
This skill is the "close everything out cleanly" pass before a session ends — it surfaces
anything left dangling in any of those three places rather than assuming the session's own
final message already covers it.

This is a checkpoint, not an autopilot: it reports what it finds and asks before taking any
action that changes repo state.

## Steps

1. **Check all three repos for uncommitted work.** Run `git status --porcelain` in
   `theos-playbook`, `theos-registry`, and `residoro` — all three, every time, even if one
   "probably" didn't change this session. Note untracked files too, not just modified ones.

2. **Check all three repos for unpushed commits.** `git log @{u}.. --oneline` (or
   `git status` already shows "ahead of origin" when applicable) in each repo. A repo can be
   fully committed but still have local-only commits from earlier in the session.

3. **Report findings per repo before touching anything.** For each of the three repos, state
   plainly: clean & pushed / has uncommitted changes / has unpushed commits (or both). Do not
   commit or push anything yet — ask the user first, repo by repo if the situation differs,
   since committing and pushing are exactly the kind of hard-to-fully-reverse, shared-state
   actions that need confirmation even when the whole point of this skill is "get to a
   committed/pushed state."

4. **Light memory staleness check.** Walk `MEMORY.md`'s entries and spot-check anything that
   names a specific file, table, project ref, or status as still existing (per the standard
   "before recommending from memory" rule) — a quick `grep`/`find`, not a deep audit. Flag
   anything that looks stale in the report. Do not edit `MEMORY.md` or write new memory files
   to fix what you find — surface it and let the user decide, unless they've separately asked
   you to update memory.

5. **Capture session learnings in the Registry, not in memory.** Look back over what happened
   this session — decisions made, work completed, gaps found, blockers hit, anything that
   changes what a tracer bullet's doc should say. For each learning that's tied to a specific
   tracer bullet (or capability/milestone), write it into that doc's own body — an
   "Implementation Progress" or equivalent section, the same pattern used for
   `tb-client-lifecycle-contract-expiry-001` — rather than losing it or parking it in memory.
   If no existing tracer bullet fits a learning that's clearly load-bearing, scaffold a new
   one via the `new-doc-scaffolder` skill to hold it instead of dropping it. Refresh
   `registry-index`'s `INDEX.md` afterward if any doc's frontmatter changed.
   **Never write to `MEMORY.md` or create a new memory file as part of this step** — this
   skill's whole point is that session knowledge belongs in the Registry, not in auto-memory.
   Only touch memory if the user explicitly asks you to, separately from invoking this skill.

6. **Tracer-bullet clarity check.** For every tracer bullet touched or clearly relevant this
   session, confirm its Definition of Done and "What Happens Next" / Implementation Progress
   sections are unambiguous about what's actually done versus what's still open — the same
   scrutiny `tracer-bullet-loop` applies before scaffolding the next one. Flag (don't
   silently fix) anything vague, contradictory, or missing a concrete next step.

7. **Tear down anything left running for this session.** Unlike git state, this is local and
   fully reversible (a server restarts, a tab reopens), so do it directly — no need to ask
   first, unlike commit/push:
   - Stop any dev servers started during the session (e.g. residoro's backend on port 4000,
     frontend on port 5173) — check with `lsof -i :<port> -sTCP:LISTEN` and kill the process if
     one is running and was started for this session's testing, not something the user was
     already running before you got here.
   - Close any tabs the `claude-in-chrome` extension opened for this session's verification
     work, and let its tab group tear down — call `tabs_context_mcp` to see what's open, close
     each tab in the group with `tabs_close_mcp`. Closing the group's last tab auto-removes the
     group (confirm with another `tabs_context_mcp` call — "No tab group exists" means it's
     gone). Don't touch tabs/windows the user had open before this session that aren't part of
     the MCP tab group.

8. **Final report.** A concise summary: per-repo commit/push status, any tracer bullet docs
   updated or newly scaffolded, any memory staleness flags, any tracer bullets flagged as
   unclear, and confirmation that servers/tabs from this session were torn down. Then ask what
   to do about anything still outstanding (commit? push? which repos?) — don't act on the
   outstanding items until the user confirms.

## Do not

- Do not commit or push without explicit confirmation, even though "get everything committed
  and pushed" is this skill's purpose — report first, act only after the user says so.
- Do not write new memory files or edit `MEMORY.md` as part of this skill's normal flow, even
  when you surface a session learning worth preserving — put it in the relevant tracer bullet
  doc instead (scaffold one if none fits). The user has explicitly said memory only gets
  written when they ask for it directly.
- Do not skip a repo because it seems unlikely to have changed — check `theos-playbook`,
  `theos-registry`, and `residoro` every time.
- Do not take an existing tracer bullet's Implementation Progress note at face value — check
  it against what actually happened this session before assuming it's already complete.
