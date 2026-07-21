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
- (future) Learning docs (`learn-*`, per Principle 5) — reusable patterns extracted after a
  tracer bullet ships, filed here rather than in the Registry since they're methodology, not
  a specific capability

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

## Asking questions

When asking the user to choose between options (`AskUserQuestion` or otherwise), always mark
one option as the recommended default — don't hand back a neutral list.

## Relationship to other Theos repos

- `theos-registry` — capabilities, milestones, tracer bullets (WHAT). Follows the frontmatter
  spec and workflow defined here.
- `residoro` — THE CODE. Has its own pre-existing `docs/` scaffold (CTX/ADR/STD/BPM/CAP/DS/
  DD/TS) predating this Playbook/Registry split; reconciling that scaffold against this
  foundation is a deliberate follow-up, not yet done.
