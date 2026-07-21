# Theos Engineering Principles
**Version:** 1.0  
**Created:** 2026-07-21  
**Purpose:** Define foundational principles that guide architectural decisions across Residoro and future Theos products. These are north stars, not absolute rules.

---

## Principle 1: Business Process Before Architecture

### The Principle
Design the business process first. Then design workflows. Then design data. Then design APIs. Then design UI.

**Hierarchy (in order):**
1. Business Process (What are we actually solving?)
2. User Workflow (Who does what, in what order?)
3. Business Entities (What data models enable this workflow?)
4. Permissions (Who can do what?)
5. Automation (What can be automated?)
6. Database Schema (How do we store it?)
7. API Design (How do services talk?)
8. UI Design (How does the user interact?)

**Why:** Most software fails because it starts with "What UI would be cool?" instead of "What problem are we solving?" This principle inverts that thinking.

### When to Apply
- Designing a new capability (always)
- Redesigning an existing feature (always)
- Building migrations or integrations (always)

### When NOT to Apply (Tradeoffs)

**Tradeoff 1: Speed vs. Correctness**
- **Scenario:** You have 2 hours to launch. Following this principle takes 4 hours.
- **Tradeoff:** Start with business process (even if roughly), but don't perfect it. Get user feedback on the real workflow, then refine.
- **Decision:** For MVP tracer bullets, sketch the process (30 min), then code (90 min). Refine in next iteration based on customer feedback.
- **Do NOT:** Skip business process thinking entirely. The 30 min now saves 4 hours in rework later.

**Tradeoff 2: User Wants UI, Doesn't Care About Process**
- **Scenario:** A customer says "I just want a dashboard." They skip the business process discussion.
- **Tradeoff:** Respect their time, but ask 3 clarifying questions first: "What decisions do you make on this dashboard?" "Who else needs to see it?" "What happens after they see it?"
- **Decision:** Those 3 questions ARE the business process. Document it. Then design UI.

**Tradeoff 3: Legacy System Has Messy Process**
- **Scenario:** Their current process is chaotic. Documenting it reveals their problems.
- **Tradeoff:** This is actually a feature. Migration is your differentiator. Clean up the process as part of migration.
- **Decision:** Don't force perfect process design, but DO help them see better options.

### Example: Migration Feature

**Right approach:**
1. Business Process: "User uploads CSV → system maps fields → user previews → user approves → system imports"
2. Workflow: "Who uploads? Admin. Who reviews? Team Lead. Who gets notified? All users with properties."
3. Entities: Property, Listing, Mapping, ImportBatch, MappingRule
4. Permissions: Admin can import. Team Leads can preview. Agents can't import.
5. Automation: Send summary email after import completes.
6. Database: Design import_batches, field_mappings, etc.
7. API: /migrations/preview, /migrations/execute
8. UI: "Upload CSV" button → mapping UI → preview → confirm

**Wrong approach:**
- "Let's build a fancy file upload UI" → find out later the user needs to preview before importing → rework everything

---

## Principle 2: Configuration Over Hardcoding

### The Principle
Every time you're tempted to hardcode a business rule, ask: "Will this be different for another brokerage?"

If the answer is yes, make it configurable instead.

**Examples of hardcoding (BAD):**
```python
# Hardcoded role assignment
if user.role == 'admin':
    return ['property_create', 'property_delete', 'team_manage']
```

**Examples of configuration (GOOD):**
```python
# Configuration-driven role assignment
role_permissions = get_role_config(user.role)
return role_permissions['permissions']
```

**The rule:** If it's business logic, it's probably configurable.

### When to Apply
- Task assignment rules (which roles handle which tasks?)
- Approval workflows (who approves what?)
- Distribution channels (which platforms do we publish to?)
- Naming conventions (property codes, listing formats)
- Commission structures (if that ever becomes a feature)
- Team roles (agents, team leads, admins)
- Notification rules (who gets notified for what?)

### When NOT to Apply (Tradeoffs)

**Tradeoff 1: Complexity vs. Flexibility**
- **Scenario:** Making something configurable adds 2 levels of abstraction. Is it worth it?
- **Decision:** Yes, if it affects user workflow. No, if it's an internal optimization.
- **Example:** Role mapping? Yes, configurable. Cache invalidation strategy? No, hardcode it.

**Tradeoff 2: Performance Cost**
- **Scenario:** Looking up config on every request is slower than hardcoding.
- **Tradeoff:** Cache the config. Load it once, cache for 1 hour. Cost: ~1ms per request instead of 0.01ms.
- **Decision:** Almost always worth it. The business flexibility is worth 1ms.

**Tradeoff 3: User Gets Lost in Options**
- **Scenario:** You make something configurable, and now the admin panel has 50 settings. User is overwhelmed.
- **Tradeoff:** Good defaults + optional advanced settings. Separate "simple" and "advanced" configuration tabs.
- **Decision:** Provide 80/20 defaults. Make power users happy with advanced options. Don't overwhelm beginners.

**Tradeoff 4: Security Risk**
- **Scenario:** Letting brokers configure permissions could introduce bugs.
- **Tradeoff:** Constrain configuration. Users can't create arbitrary role names, only select from allowed presets. Permissions are validated server-side.
- **Decision:** Configuration is safe if you constrain the input space.

### Example: Task Assignment

**Right approach (configurable):**
```
Admin panel:
- Task Type: "Update property price"
- Assign to role: (dropdown: Team Lead, Listing Officer, Admin)
- Notification: "Send email to assigned role"
```
Result: Different brokerages pick different roles. Theos adapts.

**Wrong approach (hardcoded):**
```python
if task.type == 'update_property_price':
    assigned_to = 'listing_officer'  # Hardcoded
```
Result: One brokerage can't use it because they don't have listing officers.

---

## Principle 3: Tracer Bullets Over Feature Factories

### The Principle
Build the smallest end-to-end proof of a capability. Not the most complete version. Not the most polished version. The smallest version that proves the capability works.

**Tracer Bullet:** Smallest end-to-end implementation proving a capability.  
**Feature Factory:** Building every possible feature before shipping.

**Tracer Bullets:**
- CSV import (not CSV + Excel + API import all at once)
- Manual task assignment (not AI-recommended task assignment)
- Email notifications (not SMS, Slack, push, email all at once)

**Feature Factories:**
- Building 10 import formats at once
- Building the entire commission system at once
- Building marketing + CRM + analytics all at once

### When to Apply
- Every new capability (always)
- When you're uncertain about the workflow (use tracer bullets to learn)
- When you're shipping to customers (tracer bullets = faster customer validation)

### When NOT to Apply (Tradeoffs)

**Tradeoff 1: Users Want More Features Than the Tracer Bullet**
- **Scenario:** You launch CSV import. Customers ask for Excel support too.
- **Tradeoff:** Add it in tracer bullet #2. Don't block ship on nice-to-haves.
- **Decision:** Ship with 80% confidence on the core feature. Iterate based on real feedback.

**Tradeoff 2: Tracer Bullets Feel Incomplete**
- **Scenario:** Showing users a "simple" version makes Residoro look unfinished.
- **Tradeoff:** Frame it correctly. "Migration v1 imports properties. Distribution v1 comes next week." Set expectations.
- **Decision:** Transparency builds trust. Shipping incomplete features with honesty is better than promising everything.

**Tradeoff 3: Technical Debt from Tracer Bullets**
- **Scenario:** Quick implementation creates tech debt. Next tracer bullet is slower because of it.
- **Tradeoff:** Accept some debt. Accept that tracer bullet #1 is scaffolding. Refactor between bullets.
- **Decision:** "Make it work, make it right, make it fast" — in that order. Tracer bullets are the "make it work" phase.

**Tradeoff 4: Customers Compare to Competitors**
- **Scenario:** HubSpot has 100 import formats. Residoro has 1. Looks bad.
- **Tradeoff:** You're not competing on features. You're competing on trust and migration. Emphasize that.
- **Decision:** Customers are buying migration + trust, not feature count. One good feature beats 10 bad ones.

### Example: Migration Capability

**Tracer Bullet #1 (Week 1):**
- CSV import only
- Manual field mapping (user maps columns)
- Preview before import
- Success. Nothing else.

**Tracer Bullet #2 (Week 3):**
- Excel support
- AI auto-mapping (Claude suggests field mappings)
- Undo after import (rollback)

**Tracer Bullet #3 (Week 5):**
- Continuous sync (periodically re-import from source)
- Webhook-based imports (customer's system sends properties)
- Custom field handling

Each tracer bullet is ~1 sprint. Together they form the Migration capability.

---

## Principle 4: AI Proposes, Humans Approve

### The Principle
Use Claude (AI) to generate options, suggestions, and automations. But humans always review and approve before anything happens.

**Never:** AI modifies production data without human review.  
**Always:** AI generates suggestions → human reviews → human confirms → AI executes.

**Examples:**
- AI suggests task assignments. Team Lead reviews. Team Lead confirms. Tasks assigned.
- AI recommends property marketing strategy. Agent reviews. Agent modifies if needed. AI generates copy.
- AI proposes commission calculations. Admin reviews. Admin confirms. Recorded.

### When to Apply
- Generating copy or recommendations
- Automating suggestions
- Enriching data with AI
- Proposing business decisions

### When NOT to Apply (Tradeoffs)

**Tradeoff 1: Speed Cost**
- **Scenario:** AI auto-approving is faster. AI proposes, humans approve adds 1 extra step.
- **Tradeoff:** Speed vs. trust. For financial/legal decisions (commissions, contracts), trust wins. For minor things (task labels), speed might win.
- **Decision:** Auto-approve only for low-risk actions. Everything else requires human approval.

**Tradeoff 2: Users Get Lazy (Rubber Stamp)**
- **Scenario:** Users see AI suggestions and just click "approve" without reading.
- **Tradeoff:** Make the approval clear and specific. Show what will change. Make the AI reasoning visible.
- **Decision:** "Approve 50 properties for marketing?" is rubber-stamp. "Set 'Condo Manila' property to target 'Young Professionals' market. Recommended marketing channels: Facebook Ads, Instagram, Carousell." is thoughtful.

**Tradeoff 3: Emergencies Require Speed**
- **Scenario:** Price urgently needs updating. No time to wait for approval.
- **Tradeoff:** Provide fast-track approval for admins. "Auto-approve" toggle with clear warnings.
- **Decision:** Let admins turn on emergency mode with explicit consent.

**Tradeoff 4: Technical Complexity**
- **Scenario:** Building "propose-approve" workflows for every action doubles complexity.
- **Tradeoff:** Start with high-impact actions only (distribution, enrichment, assignments). Add more later.
- **Decision:** Don't over-engineer. Begin with 3–5 actions. Expand as you learn.

### Example: Marketing Recommendations

**Right flow:**
1. Admin clicks "Enrich properties with marketing strategy"
2. Claude analyzes property data
3. Residoro shows recommendations: "Property X → Target 'Luxury Buyers' → Channels: Facebook Ads, Instagram, Lamudi"
4. Admin reviews. Can modify (change target market, channels, etc.)
5. Admin clicks "Generate copy"
6. Claude generates marketing copy based on approved strategy
7. Copy is ready to post

**Wrong flow:**
- Admin clicks "Enrich properties"
- Residoro auto-updates all properties with marketing strategy
- Nobody reviews
- Wrong recommendations published (embarrassing)

---

## Principle 5: Knowledge Compounds Every Sprint

### The Principle
Every tracer bullet should extract and document reusable patterns into the Playbook.

A tracer bullet solves a specific problem. But it also teaches the company a pattern that applies to future problems.

**Examples:**
- Tracer Bullet: "Implement CSV field mapping"
- Learning: "Theos pattern: User-driven data reconciliation reduces trust friction in migration"
- Reuse: Apply to Excel imports, API syncs, webhook data

**The goal:** The Playbook grows every sprint. Future tracer bullets are faster because we documented what we learned.

### When to Apply
- After every completed tracer bullet
- When you notice a pattern working well
- When you solve a hard architectural problem
- When you learn something about customer needs

### When NOT to Apply (Tradeoffs)

**Tradeoff 1: Takes Time to Document**
- **Scenario:** You finish the tracer bullet. Documenting the learning takes 30 min. Sprint is already tight.
- **Tradeoff:** Do it anyway. Future sprint saves 2 hours. ROI: 4:1.
- **Decision:** Make documentation part of the tracer bullet definition of done. Not optional.

**Tradeoff 2: Learning Might Be Wrong**
- **Scenario:** You document a pattern based on 1 customer. Next customer proves it wrong.
- **Tradeoff:** Document it as "Candidate pattern" or "Beta learning." Update after seeing more customers.
- **Decision:** Learning evolves. Capture first version. Refine as you learn more.

**Tradeoff 3: Playbook Gets Messy**
- **Scenario:** If every tracer bullet creates a learning, Playbook becomes bloated.
- **Tradeoff:** Be selective. Not every tracer bullet yields a reusable pattern. That's okay.
- **Decision:** Only document if you think it will apply to 3+ future features.

**Tradeoff 4: Hard to Decide What to Document**
- **Scenario:** How do you know if something is "reusable"?
- **Tradeoff:** Ask: "Will the next engineer need this?" If yes, document it.
- **Decision:** When in doubt, document it. Playbook is version-controlled. Easy to prune later.

### Example: Learning from Migration

**Tracer Bullet:** CSV import pipeline (preview → approve → import)

**Learnings extracted:**
1. **Pattern: User-driven reconciliation**
   - Users must preview before production changes
   - Applies to: imports, syncs, data corrections, merges
   - Playbook entry: "Require human approval before production data changes"

2. **Pattern: Batch operations with rollback**
   - Import tracks all changes in a batch
   - Users can undo entire batch
   - Applies to: bulk updates, migrations, sync corrections
   - Playbook entry: "All batch operations must be reversible"

3. **Pattern: AI-assisted field mapping**
   - Claude suggests field mappings
   - User confirms or overrides
   - Applies to: any data reconciliation
   - Playbook entry: "Use Claude for data reconciliation; always require human approval"

**Result:** Next tracer bullet (Excel import) reuses all three patterns. 40% faster to implement.

---

## How These Principles Interact

These 5 principles work together:

```
Business Process (Principle 1)
    ↓
Configuration Over Hardcoding (Principle 2) 
    — Make the process flexible for different brokerages
    ↓
Tracer Bullets (Principle 3)
    — Prove each step of the process works
    ↓
AI Proposes, Humans Approve (Principle 4)
    — Use AI to automate parts of the process
    ↓
Knowledge Compounds (Principle 5)
    — Document what we learned for next tracer bullet
    ↓
Loop back to Business Process
    — Next iteration is faster
```

---

## Decision-Making Flowchart

When you're uncertain, ask:

```
1. Does this affect the business process? → Apply Principle 1
   
2. Is this rule different per brokerage? → Apply Principle 2
   
3. Are we tempted to build everything at once? → Apply Principle 3
   
4. Can Claude help? → Apply Principle 4
   
5. Does this teach us something? → Apply Principle 5
```

---

## What These Principles Are NOT

- **Not absolutes.** They're direction. Tradeoffs exist.
- **Not "best practices."** They're specific to Theos.
- **Not rigid.** Different phases (MVP, growth, scale) may prioritize them differently.
- **Not competitive advantages by themselves.** They're enablers of your real advantage: trust + migration.

---

## Version History

| Version | Date | Change |
|---------|------|--------|
| 1.0 | 2026-07-21 | Initial 5 principles with tradeoff discussions. Locked for Phase 1. |
