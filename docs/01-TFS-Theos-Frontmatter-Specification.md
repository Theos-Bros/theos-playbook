# Theos Frontmatter Specification (TFS)
**Version:** 1.0  
**Created:** 2026-07-21  
**Purpose:** Define consistent frontmatter structure for all Registry and Playbook documents to enable AI-first retrieval without loading full document bodies.

---

## Frontmatter Fields (Required & Optional)

Every Theos document must begin with YAML frontmatter between `---` markers, followed by Markdown body.

### Field Definitions

| Field | Type | Required? | Purpose | Example |
|-------|------|-----------|---------|---------|
| `id` | string | **YES** | Unique document identifier. Format: `type-name-001`. Used for cross-references. | `cap-migration-001` |
| `type` | enum | **YES** | Document category. Constrains what this doc can contain. | `capability`, `milestone`, `tracer-bullet`, `principle`, `learning` |
| `title` | string | **YES** | Human-readable title. Keep under 60 chars. | `Migration: CSV Import Pipeline` |
| `description` | string | **YES** | 1–2 sentence summary. AI reads this first to decide if doc is relevant. | `Handles bulk property import from CSV with AI mapping, preview, and user approval.` |
| `purpose` | string | **YES** | Why this doc exists. What problem does it solve? | `Define the end-to-end migration capability so Residoro becomes the strongest differentiator in Philippine market.` |
| `status` | enum | **OPTIONAL** | Document maturity. Helps AI know if this is stable or draft. | `draft`, `active`, `deprecated`, `archived` |
| `product` | string | **OPTIONAL** | Which Theos product this belongs to. | `residoro`, `theos-core`, `medoro` (future) |
| `relationships` | array | **OPTIONAL** | IDs of related documents. Used to navigate the knowledge graph. | `[cap-properties-001, cap-listings-001, tb-migration-csv-001]` |
| `semantic_scope` | string | **OPTIONAL** | What this doc is NOT about. Clarifies boundaries. | `Does not cover post-import enrichment (see cap-ai-enrichment-001). Does not cover external API integrations (see cap-distribution-001).` |
| `retrieval_hints` | array | **OPTIONAL** | Keywords AI should use to find this doc when context is vague. | `[migration, import, CSV, onboarding, data-import, brokerage-transfer]` |
| `ai_load_priority` | enum | **OPTIONAL** | Hint to Claude about when to load this. Helps manage context window. | `high` (always load), `medium` (load if relevant), `low` (load only if explicitly needed) |

---

## Frontmatter Template

```yaml
---
id: [type-name-###]
type: [capability|milestone|tracer-bullet|principle|learning]
title: [Title Under 60 Chars]
description: [1–2 sentence summary. AI scans this first.]
purpose: [Why this doc exists and what problem it solves.]
status: [draft|active|deprecated|archived]
product: [residoro|theos-core|etc]
relationships: [id-1, id-2, id-3]
semantic_scope: [What this doc explicitly does NOT cover.]
retrieval_hints: [keyword1, keyword2, keyword3, keyword4, keyword5]
ai_load_priority: [high|medium|low]
---
```

---

## Field Usage by Document Type

### Capability Documents
```yaml
id: cap-[feature-name]-001
type: capability
title: [Capability Name]
description: [What this permanent business area does]
purpose: [Strategic reason this capability exists]
status: active
product: residoro
relationships: [milestone IDs this capability contains]
semantic_scope: [What's explicitly NOT in this capability]
retrieval_hints: [business domain keywords]
ai_load_priority: high
```

### Milestone Documents

Milestones are opportunistic, not mandatory. Capabilities and tracer bullets are sufficient on
their own for most work — write a milestone doc only when a real cross-cutting checkpoint
justifies one (e.g. a piece of infrastructure that multiple capabilities depend on and must
exist before their tracer bullets can proceed), not as a template filled in once per capability.
A capability's `relationships` field should never reference a `mil-*` id that has no
corresponding file — either the milestone doc gets written, or the reference doesn't get added.

```yaml
id: mil-[capability-code]-001
type: milestone
title: [Milestone Name]
description: [What gets delivered at this checkpoint]
purpose: [Why this milestone exists — and why it's cross-cutting enough to need its own doc
  rather than living inside one capability]
status: draft
product: residoro
relationships: [parent-capability-id(s), tracer-bullet-ids]
semantic_scope: [What comes after this milestone]
retrieval_hints: [specific feature areas]
ai_load_priority: medium
```

### Tracer Bullet Documents
```yaml
id: tb-[capability-code]-001
type: tracer-bullet
title: [Tracer Bullet Name]
description: [Smallest end-to-end proof of capability]
purpose: [What engineering pattern does this prove?]
status: draft
product: residoro
relationships: [parent-milestone-id, related-tracer-bullets]
semantic_scope: [What's intentionally NOT in this tracer bullet]
retrieval_hints: [technical implementation keywords]
ai_load_priority: medium
```

### Principle Documents
```yaml
id: prin-[principle-name]-001
type: principle
title: [Principle Name]
description: [What is this principle?]
purpose: [Why Theos adopts this principle]
status: active
product: theos-core
relationships: [related-principle-ids]
semantic_scope: [What this principle does NOT constrain]
retrieval_hints: [philosophy, decision-making]
ai_load_priority: high
```

### Learning Documents
```yaml
id: learn-[topic]-001
type: learning
title: [What We Learned]
description: [Reusable pattern extracted from a tracer bullet]
purpose: [How this learning applies to future features]
status: active
product: theos-core
relationships: [tracer-bullet-that-taught-us-this]
semantic_scope: [When this learning does NOT apply]
retrieval_hints: [reusable-pattern, best-practice]
ai_load_priority: low
```

---

## Example: Complete Frontmatter

```yaml
---
id: cap-migration-001
type: capability
title: Migration: CSV Import Pipeline
description: Handles bulk property import from CSV with AI mapping, preview, and user approval. Core differentiator for Philippine brokerages.
purpose: Enable zero-trust onboarding of brokerages by making data migration safe, transparent, and reversible. Trust is first-class feature.
status: active
product: residoro
relationships: [mil-migration-preview-001, mil-migration-import-001, tb-migration-csv-001, cap-properties-001]
semantic_scope: Does not cover post-import enrichment (see cap-ai-enrichment-001). Does not handle continuous sync or API-based imports (see cap-distribution-001). Does not address payment or billing (see cap-payments-001).
retrieval_hints: [migration, import, CSV, onboarding, data-import, brokerage-transfer, trust, zero-trust, preview]
ai_load_priority: high
---
```

---

## How Claude Uses This Frontmatter

**Decision Flow:**

1. Claude receives a user request
2. Claude reads the frontmatter of relevant docs (does NOT open body)
3. Claude asks: "Is this doc relevant to the request?"
   - Decision based on: `description`, `purpose`, `semantic_scope`, `retrieval_hints`
4. If relevant: Load full document
5. If unclear: Load document + ask user for clarification
6. If not relevant: Skip and search elsewhere

**Context Management:**

- Claude prioritizes `ai_load_priority: high` documents
- Skips `low` priority docs unless explicitly needed
- Uses `relationships` to navigate the graph without loading everything
- Respects `semantic_scope` to avoid loading docs about different topics

---

## Writing Guidelines

### `description` Field
- **Length:** 1–2 sentences max
- **Tone:** Technical, not marketing
- **Purpose:** Scannable by AI in 5 seconds
- **Bad:** "An innovative solution for migrating data seamlessly across platforms"
- **Good:** "Handles bulk property import from CSV with AI mapping, preview, and user approval."

### `purpose` Field
- **Length:** 1–3 sentences
- **Tone:** Strategic and business-focused
- **Purpose:** Why does Theos invest in this?
- **Include:** Business value, not just what it does
- **Bad:** "Import properties from CSV"
- **Good:** "Enable zero-trust onboarding of brokerages by making data migration safe, transparent, and reversible. Trust is first-class feature."

### `semantic_scope` Field
- **Length:** 1–2 sentences
- **Purpose:** Prevent AI from loading the wrong doc
- **Format:** "Does NOT cover X (see doc-id). Does NOT handle Y (see doc-id)."
- **Bad:** "Just imports CSV"
- **Good:** "Does not cover post-import enrichment (see cap-ai-enrichment-001). Does not handle continuous sync or API-based imports (see cap-distribution-001)."

### `retrieval_hints` Field
- **Length:** 4–8 keywords max
- **Purpose:** Help Claude find this doc when context is vague
- **Include:** Synonyms, related concepts, business terms
- **Bad:** `[import, csv]`
- **Good:** `[migration, import, CSV, onboarding, data-import, brokerage-transfer, trust, zero-trust, preview]`

---

## Validation Checklist

Before a document is published to the Registry or Playbook:

- [ ] `id` is unique and follows naming convention
- [ ] `type` is one of the allowed enums
- [ ] `title` is under 60 characters
- [ ] `description` is 1–2 sentences, scannable in 5 seconds
- [ ] `purpose` explains strategic value, not just functionality
- [ ] `semantic_scope` clarifies what's NOT in this doc + references related docs
- [ ] `retrieval_hints` includes 4–8 keywords with synonyms
- [ ] `relationships` references real document IDs
- [ ] `ai_load_priority` is realistic (most docs are `medium`)
- [ ] Frontmatter is YAML-valid (no syntax errors)

---

## When to Create a New Document

Ask yourself:

1. **Does this have its own frontmatter?** → Yes? Create document.
2. **Is this important enough to reference from other docs?** → Yes? Create document.
3. **Would Claude need to decide "should I load this?"** → Yes? Create document.
4. **Or is this detail inside another document?** → Keep it inline in the parent doc.

**Example:**
- "Migration" → Capability doc (important, referenceable)
- "CSV parsing details" → Section inside Migration capability doc (tactical, not strategic)

---

## Version History

| Version | Date | Change |
|---------|------|--------|
| 1.0 | 2026-07-21 | Initial TFS spec. Locked for Phase 1. |

---

## Next Steps

1. Apply TFS to all existing Registry documents
2. Use as template for new Playbook documents
3. Review in Phase 2 if frontmatter feels insufficient
