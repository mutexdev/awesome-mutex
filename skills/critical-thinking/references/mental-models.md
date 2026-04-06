# Mental Models Reference — Critical Thinking

A curated catalog of mental models for software engineering decisions, organized by
the type of reasoning failure they address. Use these to select the right pressure
for the right situation.

---

## Root Cause Models

### Five Whys
Drill from symptom to systemic cause by asking "why" iteratively until you hit an
organizational or structural root, not just a technical one.

- "Why did this happen?" → "Why did *that* happen?" → repeat until you reach a policy,
  incentive, or process failure
- Stop when the answer is outside the team's control or requires a structural change
- Warning: five is a heuristic, not a rule — stop when the cause is systemic, not when
  you've hit the count

**Software engineering use:** Debugging recurring incidents, repeated class of bugs,
persistent technical debt growth.

### Fishbone / Ishikawa
Multi-causal analysis. When a problem has many contributing factors, map them across
categories to prevent single-cause fixation.

Categories for software systems:
- **People** — skills, knowledge, incentives, communication
- **Process** — development workflow, review practices, deployment pipeline
- **Technology** — tooling, dependencies, infrastructure
- **Data** — inputs, state, assumptions about schema
- **Environment** — load, network, adjacent services

**Software engineering use:** Post-mortems, architecture reviews where multiple systems
interact.

### MECE Decomposition
Mutually Exclusive, Collectively Exhaustive. When decomposing a problem space, ensure
the categories don't overlap and leave no gap.

Test: "If I addressed every category, would the problem be fully solved? Does any
scenario fall into two categories at once?"

**Software engineering use:** Identifying test coverage gaps, designing error handling
taxonomies, partitioning responsibilities between services.

---

## Decision-Making Models

### Pre-Mortem
Project the decision forward to a failure state and work backwards. More effective
than asking "what could go wrong?" because it bypasses optimism bias.

Prompt: "Imagine it's 12 months from now. This decision has caused a serious problem.
What happened? What was the root cause?"

Variants:
- **Technical pre-mortem:** Production incident, data loss, performance degradation
- **Organizational pre-mortem:** Team friction, knowledge silos, onboarding failure
- **Business pre-mortem:** Feature ignored by users, wrong problem solved, too slow to ship

### Inversion
Ask the negative first. Instead of "how do we succeed?" ask "how do we guarantee failure?"
Then avoid those conditions.

Inversion questions:
- "How would we deliberately cause this exact problem?"
- "If we wanted this to be unmaintainable in 18 months, what would we do?"
- "What would make this impossible to debug?"

**Why it works:** The failure space is often easier to enumerate than the success space.
Humans are better at recognizing problems than designing solutions.

### Regret Minimization
Frame the decision from the perspective of a future self looking back.

- "Which choice will I regret less in 10 years?"
- "Is this a one-way door (hard to reverse) or a two-way door (easy to undo)?"
- "Would I be comfortable defending this decision to a team retrospective?"

For software: Prefer two-way doors. When facing a one-way door, apply more scrutiny.

### Preserving Optionality
When uncertainty is high, prefer choices that keep future options open.

- "What does this make it impossible to do later?"
- "What lock-in does this create — technology, vendor, data model?"
- "Is the irreversibility proportional to the confidence level in this decision?"

**Software engineering use:** Database schema decisions, framework selection,
API contract design, infrastructure choices.

### Asymmetric Risk Evaluation
Map upside vs downside asymmetry before committing.

- **High upside, recoverable downside** → bias toward action
- **Low upside, unrecoverable downside** → bias toward caution
- "What's the worst realistic outcome, and is it survivable?"
- "What's the cost of being wrong here vs the cost of moving slowly?"

---

## Critical Evaluation Models

### Chesterton's Fence
Never remove or change something until you understand why it exists.

"In the matter of reforming things, there is one principle... do not remove a fence
until you know why it was put up."

Questions:
- "Why does this code/pattern/decision exist?"
- "What problem was it solving when it was written?"
- "Who made this decision, and what did they know that you might not?"

**Software engineering use:** Refactoring legacy code, removing "dead" code, simplifying
"over-engineered" systems. The complexity you're removing usually has a reason.

### Steelmanning
Construct the strongest possible version of the opposing view before dismissing it.

Steps:
1. State the opposing position as its own best advocate would
2. Find the most compelling evidence for it
3. Identify what it gets right that your position underweights
4. Only then evaluate the tradeoffs

**Failure mode to avoid:** Strawmanning — attacking a weak version of the opposing view.
If you find yourself saying "people who disagree think X" and X sounds obviously wrong,
you've built a strawman.

### Second-Order Thinking
Move past the immediate consequence to the consequence of the consequence.

First-order: "This change will make the API faster."
Second-order: "A faster API will increase usage. Increased usage will expose edge cases
we haven't tested. Untested edge cases will cause incidents."

Questions:
- "And then what happens?"
- "What does *that* change?"
- "Who else is affected by this change downstream?"
- "What behavior does this incentivize in the team?"

### The 10/10/10 Rule
Evaluate decisions across three time horizons:
- "How will I feel about this in 10 minutes?" (immediate pressure/relief)
- "How will I feel about this in 10 months?" (medium-term consequences)
- "How will I feel about this in 10 years?" (long-term regret)

**Software engineering use:** Shortcut decisions, technical debt choices, "quick fix"
vs "right fix" tradeoffs.

---

## Cognitive Bias Countermeasures

### Confirmation Bias
**What it is:** Seeking and interpreting evidence in a way that confirms existing beliefs.

**How to detect:** The engineer only cites evidence that supports the current approach.
Contrary evidence is "an edge case" or "not relevant here."

**Countermeasure questions:**
- "What evidence would change your mind?"
- "Where have you actively looked for disconfirming evidence?"
- "What does the best argument against this position say?"

### Anchoring Bias
**What it is:** Over-weighting the first piece of information encountered.

**How to detect:** The first solution mentioned is still the working solution with no
systematic comparison to alternatives.

**Countermeasure questions:**
- "If you'd heard about a completely different approach first, would you still choose this one?"
- "Set aside your current solution. What would you design from scratch?"

### Planning Fallacy
**What it is:** Systematic underestimation of time, cost, and complexity — and
overestimation of benefits.

**Research finding:** On average, projects take 2–3× longer than estimated. Humans
apply best-case scenarios to their own plans while correctly applying base rates
to others'.

**Countermeasure questions:**
- "What's the reference class — similar projects at this scope and team size. What was their actual outcome?"
- "What has surprised you on the last three similar projects?"
- "What would you estimate if you assumed something unexpected goes wrong?"

### Curse of Knowledge
**What it is:** Once you know something, it's hard to imagine not knowing it. Leads
to explanations and designs that assume context others don't have.

**How to detect:** The engineer's explanation of the decision requires significant
context to parse; they're surprised when others don't understand it immediately.

**Countermeasure questions:**
- "How would you explain this to an engineer joining the team tomorrow with no prior context?"
- "What would someone unfamiliar with this codebase misunderstand about this decision?"

### Sunk Cost Fallacy
**What it is:** Continuing a course of action because of past investment rather than
future value.

**How to detect:** Justification includes "we've already invested X in this" or
"we can't throw away the work."

**Countermeasure questions:**
- "If you were starting today with no prior work done, would you make the same choice?"
- "What is the *future* value of continuing this path, independent of past investment?"

### Availability Heuristic
**What it is:** Overweighting failure modes that are recent or memorable, underweighting
ones that haven't been experienced.

**Countermeasure questions:**
- "What failure modes are you *not* thinking about because they haven't happened to you recently?"
- "What failures have affected teams working on similar problems at other companies?"
- "What's the failure mode that has never happened to your team but has happened to others?"

---

## Systems Thinking Models

### Bright Spots Analysis
Instead of focusing only on what's failing, examine what's working — and understand why.

"Where has a similar problem been solved well? What's different about that context?"

**Software engineering use:** When a team has both high-performing and struggling
components, studying the high-performing ones reveals what the struggling ones lack.

### Constraint Theory
Every system has a single binding constraint that determines throughput. Optimizing
non-constraints is wasted effort.

Questions:
- "What is the actual bottleneck in this system?"
- "If you fixed this, would overall throughput improve — or would a different constraint
  immediately become the bottleneck?"
- "Are you solving the constraint or a symptom of the constraint?"

### Feedback Loop Mapping
Identify reinforcing (amplifying) and balancing (stabilizing) loops in a system.

- **Reinforcing loops** accelerate change in one direction — technical debt compounds,
  performance improvements attract more users, team morale affects quality which affects morale
- **Balancing loops** resist change — tests slow down shipping, code review catches bugs
  before they compound, monitoring triggers intervention

Questions:
- "What feedback loop does this change create or break?"
- "Is this intervention targeting a symptom or a loop?"

---

## Communication & Collaboration Models

### Disagree and Commit
When a decision is made through a legitimate process, commit fully even if you
personally disagree. Half-hearted commitment produces worse outcomes than either
full commitment or a reopened decision.

Question to surface this:
- "Are you actually uncertain about this decision, or have you already decided and are
  looking for permission to commit?"

### Writing as Thinking
If a position can't be written down clearly, it hasn't been fully reasoned.

- "Could you write a one-paragraph summary of this decision, the alternatives you
  considered, and why you chose this approach?"
- "What would the ADR (Architecture Decision Record) for this look like?"

### The Rubber Duck Test
Explain the problem to a non-expert (or a rubber duck). The act of verbalizing often
surfaces the flaw.

In critical thinking sessions: "Explain this decision to me as if I know nothing
about your codebase or the problem domain."

---

## Quick Reference — Question by Situation

| Situation | Model | Question |
|-----------|-------|----------|
| "I'm going to rewrite this" | Chesterton's Fence | "Why does the current approach exist?" |
| "This will be fast" | Planning Fallacy | "What's the reference class for similar work?" |
| "Everyone agrees this is right" | Confirmation Bias | "Who hasn't been asked?" |
| "We've already invested so much" | Sunk Cost | "Starting fresh today, would you make the same choice?" |
| "This is obviously the right pattern" | Steelmanning | "What's the strongest case against it?" |
| "It'll probably be fine" | Pre-Mortem | "Assume it isn't. What went wrong?" |
| "This is a small change" | Second-Order | "What does this make harder to change later?" |
| "We need to move fast" | Optionality | "What doors does this close?" |
| "This is how everyone does it" | Five Whys | "Why do they do it that way?" |
| "The solution is obvious" | Inversion | "How would we guarantee it fails?" |
