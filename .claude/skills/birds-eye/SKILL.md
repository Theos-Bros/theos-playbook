---
name: birds-eye
description: Full-app technical review producing an updated PRD, TDD/architecture doc, API spec, data model, ADRs, and RFCs (as needed). Use when the user asks for a "full review of the app", a "birds eye" pass, or an audit/assessment ahead of scaling, migrating, or onboarding — anything that means "survey everything, tell me where it stands, and bring the docs current." Not for a single-feature review — that's a normal code review.
---

## What this is

A breadth-first survey of an entire product (code + its docs), producing an honest picture of
where reality and documentation diverge, then closing that gap. It is not a deep dive into one
subsystem — that's a normal review. It is also not a silent doc-refresh — every consequential
finding gets surfaced and decided with the user before anything is drafted.

This skill came out of a real run (2026-07-27, residoro): a pre-scaling audit that found an
architecture doc still describing a dropped no-code frontend, a security doc describing an
enforcement mechanism that had quietly become dead code, 12 of ~19 database tables with zero
documentation, and a whole business-model domain missing from the PRD. None of that was
discoverable by asking the user questions — it required actually reading the code.

## Step 1: Scope the review before touching anything

Ask, one question at a time (always with a recommended default):

1. **What's driving this now?** (housekeeping vs. pre-scaling/pre-migration audit vs. onboarding
   prep vs. stakeholder prep) — this sets the rigor and framing for everything downstream.
2. **Breadth**: narrow-and-deep on the riskiest area first, full breadth in one pass, or a
   user-specified list. Full breadth is usually right for a first "birds eye" pass; narrow-deep
   is right when the user already knows where the risk is.

**If the target repo has more than one plausible documentation system** (a product-local doc
tree *and* a cross-product registry/wiki, for example), do not guess how they relate. Check git
history to find out which was created when, which has stayed alive (recent commits touching it)
vs. gone stale, and present that evidence before asking the user how to reconcile them. Guessing
here wastes the entire rest of the review if the premise is wrong.

## Step 2: Survey in parallel, not serially

Break the codebase into independent subsystems (typically: backend + data model + auth,
frontend, infra/ops/deployment, and a cross-check of "what the docs/registry claim shipped" vs.
"what's actually in the code") and launch one background agent per subsystem in a single
message. Each agent prompt must be fully self-contained — a fresh agent has no memory of this
conversation — and must explicitly ask for **information-dense, structured output: concrete file
paths, exact table/route names, not vague prose** — because another Claude instance synthesizes
these reports, not a human skimming for gist.

Do not race the agents: report status as each one lands, but hold the full assessment until all
are in.

## Step 3: Synthesize, prioritize, and stop before drafting

Combine the survey findings into one report ordered by consequence, not by which agent found it
first. Lead with the single most structurally important finding (the one that would change how
everything downstream gets written if resolved differently). Group the rest by theme. End with
an explicit list of open decisions — flag which ones are genuine judgment calls worth an RFC
(more than one defensible path) versus which are just corrections with an obvious right answer
(fix directly, don't ceremony them into a decision document).

**Present this and ask for a priority/redirect before drafting anything.** The user may know
constraints (budget, timeline, what's already decided) that reframe the whole priority order.

## Step 4: Resolve open decisions as real RFCs, one at a time

For each genuine judgment call: draft an RFC with real options grounded in what the survey
actually found (not generic best-practice advice), pros/cons per option, and a recommendation.
Then walk the user through each decision inside that RFC **one question at a time** (same
recommended-default convention as Step 1) — don't dump all decisions into one mega-question.
Record the actual decision inline in the document as it's made, not as a hypothetical, and mark
the RFC's status Approved once every decision inside it is recorded. If a decision has a
follow-up (an implementation that should ship as a separate future unit of work, or a document
that needs correcting as a result), say so explicitly in the RFC rather than letting it become
an implicit unresolved thread.

If a decision corrects or supersedes something recorded as immutable by convention (an ADR, a
locked decision record) — check the target repo's own stated convention before rewriting
anything. If the convention says decisions are immutable and superseded by a new record, write
the new record and leave a pointer on the old one; don't rewrite history.

## Step 5: Draft/refresh the actual deliverables

Only after Steps 1–4 have resolved what needs resolving. Ground every new or refreshed document
in primary sources — read the actual schema migrations, route source, and commit history, not
just the survey agents' prose summaries — especially for anything that needs to be exact (a data
dictionary's column types, an API spec's request shapes). Survey-agent output is a map of where
to look, not a substitute for looking.

If a target doc type doesn't exist yet in the repo's own taxonomy (e.g. an API spec folder with
no defined document type), fix that gap first with a small, explicit edit before populating it —
don't leave a new content type silently orphaned from the taxonomy that's supposed to describe
it.

**When refreshing a document that's meant to be read first by anyone (or any AI) onboarding onto
the codebase, actively hunt for claims that are flat wrong, not just outdated** — a stale
roadmap is an annoyance; a stale claim about what the tech stack *is* actively misleads whoever
reads it next. These are worth calling out explicitly in the doc itself, not silently corrected.

## Step 6: Review before committing

Before committing a large batch of changes, show the user a diffstat across every affected repo,
and offer (don't force) full diffs of the most substantively-rewritten files — especially ones
that were previously marked "Approved"/authoritative and got a real rewrite, not just an
addition. Commit per-repo (or per logical grouping if a single repo's changes span clearly
distinct concerns), with a message that explains *why* each change happened, not just what
changed — the review's own findings are the "why."

## Do not

- Do not ask the user a scoping question you could answer yourself by reading the code or git
  history first (e.g. "which doc system is authoritative" when the commit dates already answer
  a large part of it).
- Do not silently pick a reconciliation model between two competing documentation systems —
  that's the user's call, made with evidence in front of them.
- Do not skip the recommended-default convention on any question asked during this review.
- Do not fabricate rationale for a document — every claim should trace back to something the
  survey actually found (a specific file, migration, or commit), not general software-engineering
  advice dressed up as a finding.
- Do not draft the full deliverable suite in one uninterrupted burst without checking in — this
  is a large enough effort that natural checkpoints (after synthesis, after each RFC, before
  committing) matter, even when the user has said "keep going."
- Do not commit a large multi-repo batch without giving the user a chance to see what changed
  first.
