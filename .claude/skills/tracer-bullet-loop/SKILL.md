---
name: tracer-bullet-loop
description: Verify a tracer bullet is actually finished, then help decide and scaffold the next one based on what the current one deliberately deferred. Use when the user says a tracer bullet is done, asks what to work on next in the Registry, or asks to "finish TB-N" / "start the next tracer bullet".
---

This is the tracer-bullet-first workflow in executable form. See this repo's `CLAUDE.md`
for the full rationale; this skill is the step-by-step procedure.

## Step 1: Verify the current tracer bullet is actually finished

Read the full body of the tracer bullet doc in question (frontmatter alone isn't enough for
this check). Confirm all of:

- [ ] frontmatter `status` is `active`, not `draft`
- [ ] the doc has a `## Context` section with the specific excerpts it needs embedded
      directly (a Decision from its parent capability, the relevant Principle's actual
      text) — not just an ID reference the reader has to go chase down
- [ ] Technical Design has concrete artifacts inline (SQL schema, API request/response
      shapes, or pseudocode) — not just prose description
- [ ] a Definition of Done section exists

If anything is missing, say so and fix it (or ask the user how they want it handled) before
treating the tracer bullet as finished. Don't move to Step 2 on an unfinished doc.

## Step 2: Find what this tracer bullet deliberately deferred

Look at the doc's "What doesn't happen yet" / "What Happens Next" section and its
`semantic_scope` frontmatter field — these name what's explicitly out of scope. That's the
raw material for the next tracer bullet.

**Important:** the parent capability doc's "Tracer Bullets (Sprints)" list is a sketch made
before this tracer bullet existed — treat it as inspiration, not a commitment. What THIS
tracer bullet actually revealed takes priority over what was pre-planned.

## Step 3: Propose, don't assume

Tell the user what you think the next tracer bullet should cover and why (tie it to the
specific deferred item from Step 2), and ask them to confirm or redirect. Do not create any
new file until they've confirmed the scope.

## Step 4: Scaffold the next tracer bullet

Once confirmed, hand off to the `new-doc-scaffolder` skill to create
`registry/tracer-bullets/tb-<name>-<next-number>.md` (type: tracer-bullet, `status: draft`),
including a `## Context` section pre-populated with the excerpts this new tracer bullet will
need.

## Step 5: Refresh the index

Run the `registry-index` skill to update `INDEX.md` — a doc changed (status flip) and/or a
new one was added.
