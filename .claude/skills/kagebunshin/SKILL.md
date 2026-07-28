---
name: kagebunshin
description: Fan out several small, independent draft tracer bullets to parallel sub-agents instead of working them one at a time. Use when the user says "kagebunshin", asks to "clone out" the backlog, or wants multiple minute tracer bullets done in parallel. Scopes what's actually parallelizable (existing draft TB docs plus unscoped backlog items), screens out anything that overlaps another tracer bullet's footprint, lets the user pick the batch, then dispatches one sub-agent per pick in its own residoro git worktree.
---

## What this does

The normal tracer-bullet-first workflow (`tracer-bullet-loop`) is deliberately sequential:
one tracer bullet at a time, next one chosen only after the current one ships. That's right
for work with real dependencies, but a chunk of the backlog is often several *genuinely
independent*, minute tracer bullets (a badge here, a filter tab there) that gain nothing from
being done one-by-one. Kagebunshin — the shadow-clone jutsu — is the escape hatch: split off
several agent "clones," each taking one small independent tracer bullet, running at the same
time instead of in a single sequential thread.

The entire value of this skill is the non-overlap guarantee. A batch of parallel clones that
silently collide on the same file, table, or state machine is worse than sequential work, so
most of this skill is about screening candidates out, not fanning them in.

## Step 1: Establish current state

Run the `resume` skill's state-check (memory + `registry-index` refresh + a look at
residoro's recent git log) rather than re-deriving it by hand — kagebunshin needs the same
"what's actually in flight" picture resume produces. In particular, note:

- Which tracer bullets are already `status: active` (shipped) vs. `status: draft` (open).
- Any tracer bullet currently being worked by the primary session right now — that one is
  off-limits to kagebunshin entirely, clones don't touch it.

## Step 2: Assemble the candidate pool

Pull from two sources:

1. **Existing `status: draft` tracer-bullet docs** in `registry/tracer-bullets/` (from the
   index — frontmatter only).
2. **Unscoped backlog items** — e.g. project memory queues like the UI-feedback backlog —
   that haven't been written up as tracer-bullet docs yet. For each, note its likely
   capability and a rough footprint (files/tables/state machine it would touch) from
   whatever context already describes it. Don't fully scaffold these yet — that's Step 5,
   and only for items actually chosen, so ideas that don't get picked this round stay as
   loose backlog notes rather than half-finished draft docs.

## Step 3: Screen out anything that overlaps

Build a same-batch conflict check across the whole candidate pool before offering anything.
Exclude (or flag for the user to arbitrate) a candidate if:

- It touches the same file(s), DB table(s), or migration surface as another candidate in the
  pool.
- It shares a state machine or lifecycle with another candidate (e.g. two items that both
  touch a listing's status ladder, or both touch lead-closing behavior) — these need to be
  sequenced, not parallelized, even if they look small individually.
- Its own notes say it extends, depends on, or is blocked by another item's fate — a
  dependency chain isn't a parallel batch.
- It overlaps a tracer bullet that's currently `status: active`-in-progress on the primary
  thread (Step 1).

Report the excluded/flagged candidates and *why*, not just the clean list — the user may know
a flagged overlap is actually fine, but that's their call, not a silent default.

## Step 4: Let the user pick the batch

Present the surviving non-overlapping candidates via `AskUserQuestion` (multiSelect) with one
recommended subset marked — if there are more clean candidates than are comfortable to review
at once, recommend capping the batch (roughly 3–4) rather than recommending "everything." More
clones than that stops being faster in practice once someone has to review and merge each one.

## Step 5: Scaffold anything not yet a doc

For any selected item that's still a raw backlog note (not yet a tracer-bullet doc), run
`new-doc-scaffolder` now — including its clarifying questions — to produce a proper
`status: draft` doc with a self-contained `## Context` section. Do this only for picks, not
the whole pool.

## Step 6: Dispatch one clone per pick

For each selected tracer bullet, launch an `Agent` call with `isolation: "worktree"` rooted in
`residoro` (background, not foreground — these run concurrently). Brief each clone with:

- The full tracer-bullet doc content inline (Context, Technical Design, Definition of Done) —
  it has no memory of this conversation.
- An explicit statement of the file/table boundary it owns, and an instruction not to touch
  anything outside that boundary even if it seems related.
- Instructions to implement, verify against the running app (not just types/tests — see this
  repo's general testing guidance), and commit locally to its own worktree branch — but
  **not** to push, merge, or touch `theos-registry` itself. Status flips and the "Ship tb-X"
  commit happen centrally in Step 8, one at a time, after review — not from inside a clone.

Send all the launch calls in one message since they're independent of each other.

## Step 7: Review each clone as it reports back

Clones run in the background; don't poll. When a completion notification arrives, review that
clone's worktree diff/branch before doing anything with it — treat "the clone says it's done"
as a claim to verify, same as any other sub-agent report. Summarize what it built and ask the
user before merging or pushing that branch (git safety protocol: merges and pushes always get
confirmed, not assumed).

## Step 8: Consolidate

Once the user approves a clone's result: merge its worktree branch, flip that tracer bullet's
`status` to `active` in `theos-registry` and update its parent capability's notes, following
this repo's existing "Ship tb-X: flip to active, ... verified live" commit convention. Do this
one clone at a time, not batched, so each flip is individually reviewable. After all approved
clones are merged, run `registry-index` once to refresh `INDEX.md`. Clean up merged worktrees,
but ask before deleting a worktree/branch that wasn't merged (it may hold work the user wants
to keep or revisit).

## Do not

- Do not offer two candidates in the same batch that touch the same file, table, or lifecycle
  state machine — sequence those instead, even if each one looks small.
- Do not scaffold every backlog item up front "just in case" — only the ones actually picked
  this round.
- Do not let a clone touch `theos-registry` or flip any `status` field itself — that happens
  centrally in Step 8 after review.
- Do not merge, push, or delete a worktree/branch without the user's explicit go-ahead, per
  clone.
- Do not recommend dispatching more clones than the user can reasonably review in one pass.
- Do not treat a clone's own "done" report as verified — check its diff before merging.
