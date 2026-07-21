---
name: new-doc-scaffolder
description: Scaffold a new TFS-compliant capability, milestone, or tracer-bullet Registry doc with pre-filled frontmatter and the standard section skeleton, instead of hand-writing frontmatter from memory each time. Use when the user asks to create, start, or write a new capability, milestone, or tracer-bullet doc.
---

## Step 1: Check for a duplicate first

Run (or reuse a fresh result from) the `registry-index` skill and check the proposed `id`
isn't already taken and doesn't obviously overlap an existing doc's `semantic_scope`.

## Step 2: Gather required fields — ask, don't guess

Per `theos-playbook/docs/01-TFS-Theos-Frontmatter-Specification.md` (read it if you haven't
already this session; don't re-read if you have):

- `id` (`cap-`/`mil-`/`tb-` + name + `-001`), `type`, `title` (<60 chars)
- `description` (1–2 sentences, scannable in 5 seconds)
- `purpose` (business/strategic reason, not just what it does)
- `relationships` (real IDs only — verify via the index, don't invent one)
- `semantic_scope` (what this doc explicitly does NOT cover, with pointers to the doc that
  does cover it)
- `retrieval_hints` (4–8 keywords/synonyms)
- `product`, `status` (new docs start `draft`), `ai_load_priority`

Ask the user for anything not obviously derivable from the conversation. Don't invent
business rationale on their behalf.

## Step 3: Fill the section skeleton for the doc type

Match the structure and tone of existing docs in `registry/capabilities/` and
`registry/tracer-bullets/` — don't invent a new structure per doc.

**Capability:** Summary, Business Value, What Gets Delivered (milestones), How It Works,
Technical Architecture (data models + key design decisions), Permissions & Roles, Automation
& Tasks, Success Criteria, What's NOT in This Capability, Dependencies, Tracer Bullets
(Sprints), Decisions, Related Documents, Notes.

**Tracer bullet:** `## Context` (embedded excerpts — see `tracer-bullet-loop` skill),
Summary, User Story, End-to-End Flow, Technical Design (schema/API/pseudocode inline),
Definition of Done, What Happens Next, Related Documents.

**Milestone:** lighter-weight — What Gets Delivered, Success Criteria, Related Tracer
Bullets. (Note: `registry/milestones/` doesn't exist yet as of this skill's writing — create
it if this is the first milestone doc.)

## Step 4: Write it, then refresh the index

Write the file to the correct folder under `theos-registry/theos-registry/registry/`, then
run the `registry-index` skill so `INDEX.md` reflects the new doc.

## Do not

- Do not skip Step 2's questions to move faster — an incomplete `semantic_scope` is exactly
  what causes future dangling-reference and duplicate-doc problems.
- Do not silently mark a brand-new doc `status: active` — new docs start `draft`.
