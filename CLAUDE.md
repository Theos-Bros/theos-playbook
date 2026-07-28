# theos-playbook — Working Agreement

This repo is Theos's Playbook: the company-wide **HOW we build** methodology. It is
reusable across every Theos product (Residoro today, others later) — it does not itself
describe what any product does; that's `theos-registry` (WHAT we're building) and, further
downstream, each product's own repo (e.g. `residoro`, THE CODE).

## Contents

- `docs/01-TFS-Theos-Frontmatter-Specification.md` — required YAML frontmatter for every
  Registry doc (capability, milestone, tracer-bullet, principle, learning)
- `docs/02-Theos-Engineering-Principles.md` — the 5 engineering principles
- `docs/05-Claude-Onboarding-Guide.md` — context-budget-aware collaboration guide (how to
  paste frontmatter vs. full docs, when to let Claude ask for more)
- Learning docs (`learn-*`, per Principle 5) — reusable patterns extracted after a tracer
  bullet ships, filed here rather than in the Registry since they're methodology, not a
  specific capability. First one: `docs/learn-delegated-permissions-rls-001.md` (enforce
  per-user delegated permissions via Row-Level Security, not an app-check-then-privileged-write
  bypass — extracted from `tb-brokerage-permissions-delegation-001`).

## The tracer-bullet-first workflow

This is the methodology that applies wherever Registry docs are actually worked on (today,
that's `../theos-registry`; later, possibly a product-specific registry too):

- Work **one tracer bullet at a time** (`tb-*-001`, then `tb-*-002`, ...). Don't write out a
  whole capability's worth of milestones/tracer bullets in one pass.
- Only decide what the **next** tracer bullet is *after* the current one is finished — base
  it on what the current one revealed, not on a pre-drawn roadmap. A capability doc's
  "Tracer Bullets (Sprints)" list is a sketch, not a commitment.
- A tracer bullet is **finished** when it has: (1) a filled-in doc (flow, technical design,
  definition of done), (2) implementation artifacts inline in that doc — SQL schema, API
  shapes, pseudocode — until a real application repo exists to receive actual code, at which
  point code moves there and the doc links to it instead of embedding pseudocode, and
  (3) `status: active` in its frontmatter.
- Before opening any Registry file, read **only its YAML frontmatter** first (`id`,
  `description`, `purpose`, `semantic_scope`, `relationships`). Only load the full body if
  frontmatter doesn't answer the question at hand — and say so explicitly.
- Every tracer bullet doc must be **self-contained**: a `## Context` section near the top
  with the specific excerpts it needs (a Decision from its parent capability, a Principle's
  actual text) pasted in directly, so a future session never has to open the parent
  capability doc or `02-Theos-Engineering-Principles.md` just to work this one tracer bullet.
- When a referenced ID (`relationships:`, prose mentions) doesn't resolve to an actual file,
  don't silently skip it or invent the file — note the dangling reference inline where it's
  used.

## Skills

The workflow above is also encoded as invokable skills under `.claude/skills/`, so it
doesn't rely purely on this file being read and remembered:

- **registry-index** — builds/refreshes `theos-registry/theos-registry/registry/INDEX.md`,
  a frontmatter-only index of every Registry doc. Run before starting Registry work and
  after any doc is added/edited/removed.
- **tracer-bullet-loop** — verifies a tracer bullet is actually finished (Context section,
  inline schema/API spec, `status: active`), then helps decide and scaffold the next one
  based on what the current one deliberately deferred.
- **new-doc-scaffolder** — generates a new TFS-compliant capability/milestone/tracer-bullet
  doc with pre-filled frontmatter and the standard section skeleton.
- **resume** — run this at the start of a session picking up prior work (e.g. "let's continue
  where we left off," a fresh context window after previous Registry/residoro work). Re-derives
  status from memory + the Registry + residoro's git history rather than trusting a stale
  recollection, then reports before doing anything else.
- **kagebunshin** — the deliberate exception to "one tracer bullet at a time": screens the
  draft-TB/backlog pool for tracer bullets with genuinely non-overlapping footprints, lets the
  user pick a batch, then dispatches one sub-agent per pick in its own residoro git worktree so
  several small, independent tracer bullets can run in parallel instead of sequentially.

**Known caveat:** project-scoped skills are typically discovered relative to a session's
working directory. These live in `theos-playbook/.claude/skills/`, so they're only
guaranteed to be picked up automatically in a session whose working directory is
`theos-playbook` or a parent of it. If a session's working directory is `theos-registry` (as
is common — that's where the day-to-day tracer-bullet work happens) and these skills aren't
appearing in the available-skills listing, that's this caveat surfacing; the fix is either
to launch Claude Code from the shared `Theos-Bros` workspace root, or to mirror this
`.claude/skills/` folder into `theos-registry` as well.

## Tool selection

When a task can be done via either an MCP tool or an equivalent CLI (e.g. the Supabase CLI vs.
Supabase MCP tools), prefer the CLI whenever it's available and set up in the environment.

## Asking questions

When asking the user to choose between options (`AskUserQuestion` or otherwise), always mark
one option as the recommended default — don't hand back a neutral list.

## Relationship to other Theos repos

- `theos-registry` — capabilities, milestones, tracer bullets (WHAT). Follows the frontmatter
  spec and workflow defined here.
- `residoro` — THE CODE. Has its own pre-existing `docs/` scaffold (CTX/ADR/STD/BPM/CAP/DS/
  DD/TS) predating this Playbook/Registry split; reconciling that scaffold against this
  foundation is a deliberate follow-up, not yet done.
