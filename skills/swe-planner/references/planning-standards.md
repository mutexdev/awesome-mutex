# Planning Standards — Complete Reference

Read specific sections as needed. This file provides detailed templates and frameworks
for the planning workflow described in SKILL.md.

## Table of Contents

1. [Plan Document Template](#plan-document-template)
2. [RFC Format](#rfc-format)
3. [Architecture Decision Record (ADR)](#architecture-decision-record-adr)
4. [C4 Model Diagramming](#c4-model-diagramming)
5. [Estimation Techniques](#estimation-techniques)
6. [Risk Assessment Framework](#risk-assessment-framework)
7. [Codebase Analysis Playbook](#codebase-analysis-playbook)
8. [Implementation Step Specification](#implementation-step-specification)

---

## Plan Document Template

This is the canonical template. Adapt it to the scope of the task — small changes don't
need every section, but large changes should use all of them.

```markdown
# Plan: [Descriptive Title]

**Author:** [Agent / Human name]
**Date:** [YYYY-MM-DD]
**Status:** Draft | Under Review | Approved | In Progress | Complete
**Related:** [Links to issues, PRs, prior plans]

---

## 1. Context

[2-4 sentences explaining why this plan exists. What triggered it? What's the current
state of the system? What problem are we solving?]

## 2. Scope

### Goals
- [Specific, measurable outcome 1]
- [Specific, measurable outcome 2]
- [Specific, measurable outcome 3]

### Non-Goals
- [Thing that might seem in scope but explicitly is not]
- [Another thing we're consciously deferring]

### Success Criteria
- [How we know this is done — concrete, testable criteria]
- [Performance target, if applicable]
- [User-facing acceptance criteria, if applicable]

## 3. Codebase Analysis

### Project Structure
[Summary of relevant directory layout and file organization]

### Key Files
| File | Purpose | Relevance to this plan |
|------|---------|----------------------|
| `src/path/to/file.ts` | [What it does] | [Why it matters] |
| `src/path/to/other.ts` | [What it does] | [Why it matters] |

### Existing Patterns
[Document the patterns already established in the codebase that this plan must respect:
error handling, logging, testing, naming conventions, abstractions]

### Data Flow
[Trace the relevant data flow through the system. Use text diagrams if helpful.]

```
Request → Router → Handler → Service → Repository → Database
                                    ↓
                              External API (via Gateway)
```

### Dependencies
[Relevant libraries and their versions. Note any version constraints.]

### Constraints
[Technical, organizational, or business constraints that affect the approach]

## 4. Approach

### Decision 1: [Decision Title]

**Context:** [Why this decision needs to be made]

**Options:**

| Option | Pros | Cons |
|--------|------|------|
| A: [Name] | [Benefits] | [Drawbacks] |
| B: [Name] | [Benefits] | [Drawbacks] |
| C: [Name] | [Benefits] | [Drawbacks] |

**Selected:** Option [X]
**Rationale:** [Why this option wins, referencing the evaluation criteria]

[Repeat for each significant decision]

## 5. Implementation Steps

### Step 1: [Title]
- **What:** [Specific change to make]
- **Where:** `src/path/to/file.ts` (lines ~XX-YY)
- **Why:** [Reasoning]
- **Depends on:** None (or Step N)
- **Verification:** [How to confirm success — test command, expected output, etc.]
- **Estimated effort:** [S/M/L]

### Step 2: [Title]
...

[Continue for all steps]

## 6. Testing Strategy

### New Tests
- [ ] [Test description] — verifies [behaviour]
- [ ] [Test description] — verifies [edge case]

### Modified Tests
- [ ] [Test file] — update to account for [change]

### Manual Verification
- [ ] [Manual check description]

## 7. Risks and Mitigations

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|------------|
| [Risk 1] | Low/Med/High | Low/Med/High | [How to prevent or handle] |
| [Risk 2] | Low/Med/High | Low/Med/High | [How to prevent or handle] |

### Rollback Strategy
[How to revert if things go wrong. Be specific — which commits, which migrations, etc.]

## 8. Open Questions

- [ ] [Question that needs human input before proceeding]
- [ ] [Uncertainty that affects the approach]

## 9. Future Considerations

[Things we're consciously not doing now but should keep in mind for later]
```

---

## RFC Format

Use this format when the change is significant enough to need broader input — typically
changes that affect multiple teams, introduce new architectural patterns, or have
long-term implications.

```markdown
# RFC: [Title]

**RFC Number:** [Sequential number or slug]
**Author:** [Name]
**Date:** [YYYY-MM-DD]
**Status:** Proposed | Accepted | Rejected | Superseded by RFC-XXX
**Approvers:** [List of people/roles who need to sign off]

## Summary
[One paragraph — what is this RFC proposing and why?]

## Motivation
[Why are we doing this? What problem does it solve? What's the cost of not doing it?]

## Detailed Design

### Architecture
[How the system will look after this change. Include diagrams where helpful.]

### API Changes
[New or modified APIs — with request/response examples]

### Data Model Changes
[New or modified schemas, migrations needed]

### Security Considerations
[How this change affects the security posture]

### Performance Considerations
[Expected performance characteristics. Benchmarks if available.]

## Alternatives Considered
[What else was considered and why it was rejected]

## Migration Plan
[How to get from current state to proposed state without downtime]

## Rollback Plan
[How to revert if the change causes problems]

## Open Questions
[Things that need to be resolved before this RFC can be accepted]
```

---

## Architecture Decision Record (ADR)

Use ADRs for individual architectural decisions. ADRs are smaller than RFCs — they
capture one decision, not an entire design. Embed them in plans or keep them as
separate files in an `adr/` directory.

Based on the Michael Nygard format with MADR extensions:

```markdown
# ADR-[number]: [Title]

**Date:** [YYYY-MM-DD]
**Status:** Proposed | Accepted | Deprecated | Superseded by ADR-XXX

## Context
[What is the problem or situation that requires a decision?
Include technical and business context.]

## Decision
[The decision that was made. State it clearly and concisely.]

## Rationale
[Why this decision was made. Reference the alternatives and explain
why this option was chosen over them.]

## Alternatives Considered

### Alternative 1: [Name]
- **Pros:** [Benefits]
- **Cons:** [Drawbacks]
- **Verdict:** Rejected because [reason]

### Alternative 2: [Name]
- **Pros:** [Benefits]
- **Cons:** [Drawbacks]
- **Verdict:** Rejected because [reason]

## Consequences

### Positive
- [Good outcome 1]
- [Good outcome 2]

### Negative
- [Trade-off 1]
- [Trade-off 2]

### Neutral
- [Side effect that's neither good nor bad]
```

---

## C4 Model Diagramming

When plans need architecture diagrams, use the C4 model's four levels of abstraction.
Express diagrams in text (Mermaid or ASCII) since we're working in markdown.

### Level 1: System Context

Shows the system as a box surrounded by its users and other systems it interacts with.
Use this for high-level "what does this system do and who uses it" views.

```
┌─────────────┐     ┌──────────────────┐     ┌─────────────┐
│  Web User   │────▶│  Our Application │────▶│ Payment API │
└─────────────┘     └──────────────────┘     └─────────────┘
                            │
                            ▼
                    ┌──────────────┐
                    │   Database   │
                    └──────────────┘
```

### Level 2: Container

Decomposes the system into deployable units (web app, API, database, queue, etc.).
Most plans need this level.

```
┌──────────────────────────────────────────┐
│              Our Application             │
│                                          │
│  ┌──────────┐  ┌─────────┐  ┌────────┐ │
│  │ Frontend  │  │   API   │  │ Worker │ │
│  │ (SvelteKit)│  │  (Go)  │  │ (Go)  │ │
│  └──────────┘  └─────────┘  └────────┘ │
│                     │             │      │
│                     ▼             ▼      │
│               ┌──────────┐ ┌─────────┐  │
│               │ Postgres │ │  Redis  │  │
│               └──────────┘ └─────────┘  │
└──────────────────────────────────────────┘
```

### Level 3: Component

Shows the internal structure of a single container. Use when planning changes
within a specific service or application.

### Level 4: Code

UML-level detail. Rarely needed in plans — the implementation steps serve
this purpose better.

**Rule of thumb:** Most plans need Level 2 (Container). Only go to Level 3
if the plan involves restructuring the internals of a specific service.

---

## Estimation Techniques

### T-Shirt Sizing for Implementation Steps

| Size | Meaning | Typical Duration |
|------|---------|-----------------|
| **XS** | Trivial change — rename, config tweak, one-line fix | < 15 min |
| **S** | Single file, well-understood change | 15 min – 1 hr |
| **M** | Multiple files, some design thinking needed | 1 – 4 hrs |
| **L** | Significant new code, new patterns, multiple concerns | 4 hrs – 2 days |
| **XL** | Should be broken down further before estimating | > 2 days |

**If a step is XL, split it.** Every implementation step should be S, M, or L.

### Sequencing Strategy

Order implementation steps to maximize value delivered at every checkpoint:

1. **Foundation first** — Data models, types, interfaces
2. **Core logic second** — Business rules, algorithms
3. **Integration third** — Wire up to existing systems
4. **Polish last** — Error messages, logging, edge cases

This way, if implementation stops at any point, the codebase is in a consistent state.

---

## Risk Assessment Framework

### Risk Categorization

| Category | Examples |
|----------|---------|
| **Technical** | Library incompatibility, performance regression, data corruption |
| **Integration** | API contract changes, downstream service failures |
| **Data** | Migration failures, data loss, schema incompatibility |
| **Operational** | Deployment failures, rollback complications |
| **Security** | New attack surfaces, credential exposure |
| **Business** | Feature doesn't solve the actual problem |

### Risk Scoring

```
Risk Score = Likelihood × Impact

Likelihood: 1 (rare) → 5 (almost certain)
Impact:     1 (negligible) → 5 (catastrophic)

Score 1-6:   Low risk    → Monitor
Score 7-14:  Medium risk → Mitigate
Score 15-25: High risk   → Block until mitigated
```

### Mitigation Patterns

| Risk Type | Common Mitigations |
|-----------|-------------------|
| Data migration | Dry-run first, keep old schema until verified, write rollback migration |
| API breaking change | Version the API, maintain backward compatibility, sunset window |
| Performance regression | Benchmark before/after, set performance budgets, load test |
| New dependency | Pin version, review security advisories, check maintenance status |
| Deployment failure | Blue-green deploy, canary release, feature flags |

---

## Codebase Analysis Playbook

### Quick Analysis (~10 min) — for small, focused changes

1. Read the file(s) being changed
2. Read their imports and direct dependents
3. Read related tests
4. Check for similar patterns elsewhere in the codebase
5. Note the project's error handling and naming conventions

### Standard Analysis (~30 min) — for most feature work

Everything in Quick Analysis, plus:

6. Read the project structure (`ls -la`, key directories)
7. Read config files (`package.json`, `go.mod`, `tsconfig.json`, etc.)
8. Trace the data flow from entry point to storage
9. Identify all touch points for the change
10. Read CI/CD configuration for deployment constraints

### Deep Analysis (~60+ min) — for architecture changes, migrations, new systems

Everything in Standard Analysis, plus:

11. Map all module dependencies and their interaction patterns
12. Assess test coverage in affected areas
13. Review recent git history for context on recent changes
14. Search for TODOs, FIXMEs, and known issues in affected code
15. Check for performance-critical paths
16. Review database schemas and migration history
17. Assess security boundaries and trust zones

---

## Implementation Step Specification

Every step in a plan should follow this format to be unambiguous:

```markdown
### Step N: [Descriptive Title]

**What:** [Concrete description of the change]

**Where:**
- `src/path/to/file.ts` — [What changes in this file]
- `src/path/to/new-file.ts` — [New file: what it contains]
- `tests/path/to/test.ts` — [Test changes]

**Why:** [The reasoning behind this specific change — connects to the overall approach]

**Depends on:** Step [X], Step [Y] (or "None — can be done in any order")

**Details:**
[Pseudocode, type signatures, API contracts, or other specifics that remove ambiguity.
Not full implementation — just enough that the implementer doesn't need to make
design decisions.]

**Verification:**
- [ ] `npm test` passes (or equivalent)
- [ ] [Specific assertion or manual check]

**Estimated effort:** [S/M/L]
```

### What Makes a Good Step

- **Atomic**: Can be completed and verified independently
- **Ordered**: Dependencies between steps are explicit
- **Reversible**: Each step can be undone without affecting previous steps
- **Testable**: Has a clear verification method
- **Scoped**: Changes one concern at a time
- **Specific**: Names exact files, functions, and types

### What Makes a Bad Step

- "Refactor the module" (what module? refactor how?)
- "Add tests" (for what? testing what behaviour?)
- "Update the API" (which endpoint? what changes?)
- "Fix the bug" (which bug? what's the root cause? what's the fix?)