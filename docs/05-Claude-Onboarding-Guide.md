# Claude Onboarding Guide: How to Use Theos Efficiently
**Version:** 1.0  
**Created:** 2026-07-21  
**Audience:** You (the founder) + any future collaborators using Claude for Theos/Residoro work

---

## TL;DR: The Speed Run (2 min read)

1. **Theos uses Markdown + YAML frontmatter for all docs**
2. **Frontmatter has an `id` field** — use this to reference docs instead of copying full URLs
3. **When asking Claude for help:**
   - Tell Claude: "Here's the relevant Registry doc: [paste doc ID and/or frontmatter]"
   - Claude reads frontmatter in ~5 seconds
   - Claude asks: "Do I need the full body?"
   - Claude loads only if necessary
4. **Result:** Save ~20-30% of context window per request

---

## How the System Works

### The Problem (Before This System)

```
You: "Help me design the migration capability."
Claude: "Let me load the full theos-registry/..."
Claude: Loads 50 KB of docs
Claude: Uses 15% of context window just finding relevant info
Claude: Actual useful work starts at 20% of context window
Result: Wasted context. Fewer iterations per session.
```

### The Solution (This System)

```
You: "Here's cap-migration-001 frontmatter [paste 200 bytes]"
Claude: Reads frontmatter in 1 second
Claude: "I understand. Need full body or just proceed?"
You: "Just proceed."
Claude: Uses 1% of context window on retrieval
Claude: Actual useful work starts at 1% of context window
Result: 14% more context for actual work. More iterations.
```

---

## When to Use Claude for Theos Work

### ✅ Claude is Great For:

- **Building features:** "Here's cap-migration-001. I need to code tb-migration-csv-001."
- **Designing architecture:** "Here are the principles. How should I structure the payments schema?"
- **Writing Registry docs:** "Here's the TFS. Help me fill in this Capability template."
- **Answering questions:** "Should we implement X now or defer to phase 2?"
- **Reviewing tradeoffs:** "Here's the principle. Here's the problem. What should I do?"
- **Generating code/SQL:** "Build the migration_temp_files table based on tb-migration-csv-001."

### ❌ Claude is Not Great For:

- **Deciding which customer to target** (requires business judgment + market research you have)
- **Choosing between 5 pricing models** (Claude will give options, but you decide)
- **Hiring decisions** (Claude can help with job descriptions, not hiring judgment)
- **Conflict resolution** (if team disagrees, you facilitate)

---

## How to Ask Claude for Help

### Format 1: Quick Question (No Context Needed)

```
You: "Should we add rollback to the first migration tracer bullet, 
or defer it to TB-3?"

Claude: Answers without loading docs (uses principles + context)
```

### Format 2: Design/Build Task (Needs Registry Context)

```
You: "I need to implement tb-migration-csv-001. 
Here's the tracer bullet:
[paste frontmatter + maybe first section]

I also need to know about:
- The property schema (cap-properties-001)
- Principle 4 (AI proposes, humans approve)

Here they are:
[paste relevant sections]

Help me design the backend."

Claude: 
1. Reads frontmatter + sections you provided
2. Asks clarifying questions if needed
3. Designs backend
4. Recommends code structure
5. Maybe says: "Should I load the full cap-properties-001 doc to see all fields?"
```

### Format 3: Registry Writing (Building New Docs)

```
You: "I need to write tb-migration-preview-001. 
Here's the TFS and the parent capability:
[paste TFS frontmatter template]
[paste cap-migration-001 frontmatter]

Here's what this tracer bullet does:
- User confirms mappings
- System creates ImportBatch
- System imports properties
- Send email summary

Help me fill in the tracer bullet template."

Claude:
1. Reads TFS
2. Asks clarifying questions: "How long should import take? What if it fails?"
3. Fills in the template based on your answers
4. You review
5. You save to GitHub
```

### Format 4: Problem-Solving (Tradeoffs)

```
You: "I'm deciding between two payment models. 
Here's principle 2 (Configuration Over Hardcoding):
[paste principle]

Problem: Should the payment system be per-tenant config or global?"

Claude:
1. Reads principle
2. Explains tradeoff
3. Recommends based on principles + context
4. You decide
```

---

## What to Paste (Context Management)

### Option A: Just Frontmatter (Fastest)

```yaml
---
id: cap-migration-001
type: capability
title: Migration: CSV Import Pipeline
description: Handles bulk property import...
purpose: Enable zero-trust onboarding...
status: active
relationships: [mil-migration-preview-001, ...]
semantic_scope: Does NOT cover post-import enrichment...
retrieval_hints: [migration, import, CSV, ...]
ai_load_priority: high
---
```

**When to use:** Quick questions, design discussions, "should we do X?"  
**Context cost:** ~500 bytes  
**Time for Claude to read:** 2 seconds

### Option B: Frontmatter + Summary Section

```yaml
---
[frontmatter]
---

## Summary
[1-2 paragraphs of what this does]
```

**When to use:** Design/implementation tasks, writing new docs  
**Context cost:** ~1.5 KB  
**Time for Claude to read:** 5 seconds

### Option C: Frontmatter + Relevant Sections

```yaml
---
[frontmatter]
---

## Summary
[...]

## End-to-End Flow
[...]

## Technical Design
[...]
```

**When to use:** Coding tasks, detailed technical decisions  
**Context cost:** ~3-5 KB  
**Time for Claude to read:** 10 seconds

### Option D: Full Document

```
[entire document]
```

**When to use:** Building comprehensive solutions that need full context  
**Context cost:** ~10-20 KB  
**Time for Claude to read:** 30 seconds

---

## Example Workflows

### Workflow 1: "Help me code a feature"

```
YOU: "I'm building tb-migration-csv-001. Here's the tracer bullet:
[Paste 04-SAMPLE-tb-migration-csv-001.md frontmatter + Backend section]

I need:
1. Supabase schema (CREATE TABLE statements)
2. Backend endpoints (Node.js, using Supabase client)
3. Claude API integration for field mapping

Here are the principles that matter:
[Paste principle 4 from 02-Theos-Engineering-Principles.md]

Generate code, starting with the schema."

CLAUDE: 
1. Reads tracer bullet
2. Reads principle (AI proposes, humans approve)
3. Asks: "Should I load any other docs?"
4. You: "Load cap-properties-001 to see all available fields"
5. Claude loads it (Option B)
6. Claude generates schema + endpoints
7. You review + iterate
```

**Context used:** ~5-10 KB (efficient)  
**Iterations possible:** 8-12 (good)

### Workflow 2: "Help me write a Registry doc"

```
YOU: "I'm writing mil-migration-preview-001 (the milestone). 
Here's the TFS and the parent capability:

[Paste TFS]
[Paste cap-migration-001]

The milestone is: User confirms mappings → system imports properties → send email.
Success criteria: All 10k properties imported in <2 seconds.

Help me fill in the milestone template using the TFS."

CLAUDE:
1. Reads TFS (learns the structure)
2. Reads cap-migration-001 (learns the context)
3. Asks: "What role sends the email? What's in the email?"
4. You answer: "Admin. Summary: count + list of success/errors."
5. Claude writes milestone doc in TFS format
6. You review + save to GitHub
```

**Context used:** ~2-3 KB (efficient)  
**Iterations possible:** 5-8 (good)

### Workflow 3: "Should we do this?"

```
YOU: "Quick decision. Should we build Excel support in TB-1 
(CSV import) or keep it CSV-only?

Here's principle 3 (Tracer Bullets):
[Paste tracer-bullets principle]

And the business goal:
'Onboarding in under 1 hour.'"

CLAUDE:
1. Reads principle (tracer bullets are small)
2. Reads business goal
3. Recommends: CSV-only. Excel in TB-2. Reasons:
   - Principle says tracer bullets are minimal
   - CSV covers 90% of use case
   - Excel adds complexity, violates principle
4. You: "Agreed. Let's do it."
```

**Context used:** ~1 KB (minimal)  
**Decision time:** 2 minutes (fast)

---

## Document ID System (Quick Reference)

When you reference a doc, use its `id` field. Makes conversations easier.

**Example bad:**
```
"Can you check the thing about field mapping in 03-SAMPLE-tb-migration-csv-001.md?"
```

**Example good:**
```
"Check tb-migration-csv-001 field mapping. Paste its Backend section?"
```

**Document IDs follow this pattern:**

```
[type]-[name]-[number]

type:
  cap = capability
  mil = milestone
  tb = tracer-bullet
  prin = principle
  learn = learning

Example IDs:
  cap-migration-001
  mil-migration-preview-001
  tb-migration-csv-001
  prin-business-process-001
  learn-user-reconciliation-001
```

---

## Context Budget Per Session

**Your 5-hour session budget:**

- **Session overhead** (Claude understanding Theos): ~20 KB (5 min)
- **Document loading** (retrieving Registry/Playbook): ~30 KB max (efficient retrieval)
- **Actual work** (code, docs, decisions): ~130 KB (efficient use)
- **Total:** ~180 KB per 5-hour session

**How to stay in budget:**

1. **Start with frontmatter.** Only ask for full docs when needed.
2. **Paste smartly.** Use Option A (frontmatter) for quick questions. Use Option C (sections) for code.
3. **Reference by ID.** Instead of pasting docs over and over, reference by ID: "Like we discussed in cap-properties-001..."
4. **One goal per session.** Session 1: write TFS. Session 2: build Registry. Session 3: code migration MVP.

---

## How Claude Will Help You

### Phase 1 (Now): Foundation
- **TFS refinement** — Make sure frontmatter spec is solid
- **Principles** — Make sure 5 principles are clear + useful
- **Sample Registry docs** — Test TFS on real examples
- **Claude Onboarding** — This guide (make sure it's useful)

### Phase 2: Registry Building
- **Filling in Capability docs** — Write cap-* docs for all 8 core capabilities
- **Writing Milestone docs** — Break each capability into milestones
- **Planning Tracer Bullets** — For the first 3–5 tracer bullets (next phase)

### Phase 3: Implementation Planning
- **Schema design** — Help design Supabase schema from Registry
- **API design** — Help design endpoints from tracer bullets
- **Code generation** — Generate React/Node.js code for tracer bullets
- **Testing strategy** — How to validate tracer bullets

### Phase 4+: Coding
- **Feature implementation** — Code features based on tracer bullets
- **Debugging** — Help with bugs in Residoro
- **Optimization** — Help optimize performance after launch
- **Learning extraction** — Help write Learning docs after each tracer bullet

---

## Questions Claude Might Ask You

Claude will often ask clarifying questions instead of guessing. This is good. Examples:

```
CLAUDE: "Before I design the schema, I need to know:
1. Can a property have multiple listings? (I see cap-listings-001 but not the relationship)
2. Who can see another team's properties? (Permission question)
3. Is price in PHP or USD?"

YOU: [Answer]

CLAUDE: Now Claude is 10x more useful.
```

When Claude asks, answer briefly. Don't write essays. Claude just needs clarity.

---

## Red Flags (When to Reconsider)

If Claude says "I need the full document to answer this," it means:

**Either:**
1. The doc you pasted is incomplete (paste more)
2. Claude needs context from another doc (reference by ID, Claude asks)

**Don't:**
- Copy entire repositories
- Paste 10 docs at once
- Overwhelm with context

**Do:**
- Start small (frontmatter)
- Let Claude ask for more
- Paste incrementally

---

## Example Session Start

**Good way to start a new Claude session:**

```
YOU: "I'm the founder of Theos. 
We're building Residoro, a brokerage operating system for the Philippines.
This is Phase 1 of a multi-phase development plan.

Here's our context document:
[Paste main project overview doc]

Here are our Principles:
[Paste 02-Theos-Engineering-Principles.md]

Here's how you should work with me:
[Paste this Claude Onboarding Guide]

I'd like to [TASK]. 
Here's the relevant Registry doc:
[Paste specific doc by ID]

What questions do you have before we start?"

CLAUDE: Reads everything. Asks clarifying questions. You answer briefly.

YOU: "Let's go."

CLAUDE: Starts working efficiently in your context.
```

---

## Tips for Maximum Efficiency

### 1. **Use IDs, not filenames**
- ❌ "Look at the migration CSV document"
- ✅ "See tb-migration-csv-001"

### 2. **Start small, expand as needed**
- ❌ Paste full Registry in session 1
- ✅ Paste frontmatter. Claude asks for more if needed.

### 3. **One goal per session**
- ❌ "Design schema, code endpoints, and write docs"
- ✅ "Design schema. Code and docs next session."

### 4. **Reference previous conversations**
- ❌ Re-explain context every session
- ✅ "Like we designed in session 2..."
- If Claude doesn't know, paste the relevant doc

### 5. **Ask for code in stages**
- ❌ "Generate entire app"
- ✅ "Generate schema. We'll do endpoints next."

### 6. **Review before pushing to GitHub**
- Always read Claude's output
- Never push untested code
- Use Claude as a tool, not a replacement for judgment

---

## Troubleshooting

### Claude says: "I don't understand the context"
**Solution:** Paste more. Start with TFS + relevant principles.

### Claude generates code that doesn't match your architecture
**Solution:** Paste the architectural principles you care about. Claude will align.

### Claude asks too many clarifying questions
**Solution:** You probably pasted an incomplete doc. Paste more context upfront.

### Sessions feel inefficient (not enough iterations)
**Solution:** You're pasting too much. Start with frontmatter only. Let Claude ask.

### Claude "forgets" previous decisions between sessions
**Solution:** That's normal. Paste the relevant decisions at the start of each session.

---

## Next Steps

1. **You read this guide** (2 min)
2. **You read the TFS** (5 min)
3. **You read the Principles** (10 min)
4. **You review the sample Registry docs** (10 min)
5. **You ask Claude clarifying questions** about anything unclear
6. **You iterate on TFS/Principles** if needed
7. **Phase 2 starts:** Build the full Registry

---

## Document References

- **TFS (Theos Frontmatter Specification):** 01-TFS-Theos-Frontmatter-Specification.md
- **Principles:** 02-Theos-Engineering-Principles.md
- **Sample Capability:** 03-SAMPLE-cap-migration-001.md
- **Sample Tracer Bullet:** 04-SAMPLE-tb-migration-csv-001.md
- **This guide:** 05-Claude-Onboarding-Guide.md

All files are in `/mnt/user-data/outputs/` for your review.

---

## Version History

| Version | Date | Change |
|---------|------|--------|
| 1.0 | 2026-07-21 | Initial onboarding guide. Locked for Phase 1. |
