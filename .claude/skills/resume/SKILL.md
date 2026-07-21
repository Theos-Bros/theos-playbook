---
name: resume
description: Use at the start of a session in this Theos workspace when the user wants to pick up prior work without re-explaining context — trigger phrases like "let's continue where we left off", "let's pick this up", "let's do this", or starting a fresh session/context window after previous Registry or residoro work. Re-establishes state from memory + the Registry + residoro's git history, then reports a concise status before doing anything else.
---

## What this does

A fresh session (new context window, or a genuine restart) has no memory of the specific
decisions made in a prior conversation, only what's durable: the auto-memory system, the
Registry docs themselves, and git history. This skill re-derives "where things stand" from
those durable sources rather than assuming, then reports back before touching anything.

## Steps

1. **Check memory.** Review `MEMORY.md` and any entries it points to that look relevant —
   repo architecture, the tracer-bullet-first workflow, the residoro stack pivot (React +
   Node.js + Supabase, no WeWeb), the residoro Supabase project reference (which project is
   real, the CLI-vs-MCP account mismatch, the CLI keychain-auth gotcha), and the
   prefer-CLI-over-MCP tooling preference. Don't silently trust a memory that names a specific
   file, table, or project as still existing — spot-check anything you're about to act on.

2. **Refresh the Registry index.** Run the `registry-index` skill (not a stale copy from
   memory) to see every capability/milestone/tracer-bullet's current `status`. This is the
   real source of truth for "what's been decided," not this skill's own notes.

3. **Find what's actually in flight.** Look for any tracer-bullet with `status: active` whose
   Definition of Done isn't fully built yet in `residoro` — cross-check its doc against
   `residoro`'s actual code/schema (e.g. `git log --oneline -10` in `residoro`, and check
   which tables/endpoints described in the doc actually exist) rather than assuming the doc's
   "What Happens Next" section is still accurate. A doc can describe intent that's already
   partially or fully implemented, or a blocker it names may have since been resolved.

4. **Check residoro's Supabase CLI link is still usable.** `cd residoro && supabase status`
   or a read-only `supabase db query --linked "select 1"` — if it fails needing an access
   token, that's expected (keychain auth doesn't survive across sessions in this environment,
   see the residoro-Supabase-project memory) — ask the user for a fresh token rather than
   guessing or reusing an old one from memory (secrets are never persisted there).

5. **Report, then ask — don't just start building.** Summarize in a few sentences: what's
   done, what's the obvious next unit of work, and anything that looks like it needs a
   decision (a new blocker, a stale doc, an ambiguous next step). Let the user confirm or
   redirect before diving into a large implementation, the same way `tracer-bullet-loop`
   proposes before scaffolding.

## Do not

- Do not assume yesterday's plan is still the plan — the Registry and git history outrank any
  prior conversation's stated intentions if they've since diverged.
- Do not skip straight to writing code because a tracer-bullet doc has a Definition of Done —
  confirm scope with the user first if anything has changed since the doc was written.
- Do not treat a memory file's snapshot of external state (a Supabase project's schema, an
  account's access) as still true without a cheap live check first.
