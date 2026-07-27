---
id: learn-delegated-permissions-rls-001
type: learning
title: Enforce Per-User Delegated Permissions at the Database Layer, Not the App Layer
description: When one user can be granted a permission another user of the same role doesn't have (a delegated/toggle-able permission), give each permissioned thing its own table so RLS enforces it directly — don't check permission in application code and then write with elevated database privileges.
purpose: An app-level check followed by a privileged (service-role) write looks safe but leaves the database with no independent way to catch a future bug that skips the check. This pattern gives every future Theos product a ready answer for "how do we let an admin grant one specific user extra access to one specific thing" without reintroducing that gap.
status: active
product: theos-core
relationships: [tb-brokerage-permissions-delegation-001]
semantic_scope: Does NOT apply to permissions that are the same for every user of a given role (that's a plain role check, no delegation table needed). Does NOT apply to tenant-level isolation (see the residoro-specific ADR-003, which this pattern extends to a finer grain). Does NOT mandate a specific ORM or database — the pattern is Postgres-RLS-specific in its mechanics, but the underlying principle (row granularity, not app-level trust) applies wherever row-level security exists.
retrieval_hints: [delegation, permission, RLS, row-level security, toggle-able setting, per-user permission, admin grants access, service-role bypass, column-level security, Postgres]
ai_load_priority: low
---

## The problem this solves

Sometimes a permission isn't "does this role allow it" (a plain, static check) — it's "has an
admin specifically granted *this* user access to *this* one thing, without giving them the full
role." Residoro hit this in `tb-brokerage-permissions-delegation-001`: an admin wants to let one
trusted member edit the Sharing Templates settings, without making them a full admin.

The tempting first implementation: keep the permissioned data wherever it already lives, add an
app-level check ("does this user have a matching grant?"), and if it passes, write using the
backend's elevated database credentials (service-role / admin client) since the database's own
row-level security has no idea what "a matching grant" means.

**This works, but it's a trap.** The database no longer has any way to independently verify the
write is authorized — it just trusts whatever the app already decided. If a future route, a
refactor, or a subtle bug in the check ever lets a request reach that privileged write without
actually verifying permission, there is no second wall to catch it. You've quietly rebuilt the
"backend is 100% trusted, RLS is decorative" architecture most Theos products explicitly move
away from once they have real tenant data (see residoro's ADR-003).

## Why the obvious RLS fix doesn't work either

The instinct is right — "just add an RLS policy that checks the grant" — but if the permissioned
columns live on a shared row alongside *other*, unrelated permissioned or sensitive data, a
row-level policy can't tell them apart. Row-Level Security enforces at row granularity, not
column granularity. A member granted permission over *one* thing on that row would, under a
naive policy, gain write access to *everything* on that row — a privilege escalation, not a fix.

## The pattern

**Give each independently-permissioned thing its own table, one row per owner (tenant, user,
whatever the natural scope is).** Once a setting has its own row, RLS's native row-level
granularity *becomes* fine-grained permission enforcement for free — no trigger, no manual
column-diffing code, no service-role bypass.

Concretely, for a "grant specific users access to specific toggle-able things" system:

1. A grants table: `(scope_id, user_id, permission_key, granted_by, created_at)`, RLS: readable
   by anyone in scope, writable only by whoever can grant (e.g. an admin role).
2. One reusable helper function encoding "does the caller have the base role that always passes,
   OR a matching grant row" — e.g. Residoro's `has_settings_delegation(setting_key)`. Every
   permissioned table's own policy calls this helper instead of re-deriving the check.
3. Each permissioned *thing* gets its own table (or is split out into one if it currently shares
   a row with unrelated data), with an `UPDATE` policy that calls the helper with its own
   permission key.
4. The caller's own request-scoped database client performs the write directly. No elevated
   credentials anywhere in this path.
5. Keep an app-level check too, for a clean error message — but treat it as a UX nicety, not the
   security boundary. The database is the boundary.

Adding a new toggle-able permission later is then mechanical: one new table, one new permission
key, a policy that calls the existing helper. Not a new design decision each time.

## When to apply

- Any "an admin can grant one specific user extra access to one specific area" feature.
- Any time you're about to write `if (checkPassed) { supabaseAdmin.write(...) }` (or the
  equivalent in another stack) for a permission that varies *per individual user*, not just per
  role or per tenant.

## When NOT to apply (tradeoffs)

**Tradeoff 1: Permission is the same for every user of a role**
If every `admin` can do X and no `member` ever can, that's a plain role check — no grants table,
no per-thing table split needed. Don't build delegation machinery for something that isn't
actually delegated.

**Tradeoff 2: Migration cost**
Splitting existing shared-row columns into their own tables is more work than a single
service-role-bypass fix — a new table, a data migration, updated queries. Worth it specifically
because the alternative (service-role bypass) has no path to closing the gap later without doing
this same migration anyway. Don't take the shortcut expecting to "fix it properly later" — later
tends not to come.

**Tradeoff 3: Read cost**
A dedicated table per setting means an extra query instead of reading a column off an
already-fetched row. Negligible at the scale these products operate at; not a reason to avoid
the pattern.

## Example (residoro)

`tb-brokerage-permissions-delegation-001` / ADR-004: `workspace_sharing_settings` and
`workspace_performance_settings`, each one row per tenant, each gated by
`has_settings_delegation('sharing_templates' | 'performance')` in their own `UPDATE` policy.
Verified live: a direct database write through a delegated (non-admin) member's own credentials
— bypassing the backend API entirely — is blocked before any grant exists, succeeds once
granted, and stays blocked on the *other* setting's table even with an active grant. That last
check is the one that actually proves per-setting (not per-row) enforcement.

## Related Documents

- `tb-brokerage-permissions-delegation-001` (theos-registry) — the tracer bullet this pattern
  was extracted from
- ADR-004 (residoro, `docs/adr/`) — the concrete implementation decision record, including the
  rejected trigger-based alternative and why row-splitting won
- ADR-003 (residoro, `docs/adr/`) — the precedent this pattern extends: RLS as the real
  enforcement boundary, originally for tenant isolation, here for per-user delegation within a
  tenant
