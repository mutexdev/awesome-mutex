# Design Principles + Critique Rubric

This is the lens through which to evaluate any iOS design decision. Re-read this
when judging your own work or another designer's. The principles here are Apple's
lineage, extended for the iOS 26 era.

---

## The Six Principles

### 1. Clarity
*The interface communicates instantly and unambiguously.*

- Every text label says what it does, not what it is. "Save Draft" > "Submit".
- Hierarchy is visible at a glance: the primary action has the highest weight;
  secondary options recede.
- Icons have text labels unless universally understood (trash, share, close).
- Numbers, dates, and currency are formatted correctly for the user's locale.
- Screens answer "what" and "what next" before any decorative element appears.

**Failure signals**: Users pause to read. Multiple elements compete for attention.
You need a legend to explain the layout.

### 2. Deference
*The UI yields to content. Chrome gets out of the way.*

- Navigation bars shrink and fade on scroll. Tab bars compress.
- Toolbars and controls use materials (not solid fills) so content shows through.
- Animations don't start on every tap. Motion is reserved for transitions that
  matter.
- Color is purposeful: restraint is the default; accent colors mark primary actions.

**Failure signals**: The interface is the first thing users notice — not their data.
Gradients and shadows compete with photos. Every element demands eye contact.

### 3. Depth
*Layers and motion communicate structure.*

- Liquid Glass floats above content, never merges with it.
- Z-axis communicates functional hierarchy: modals over sheets over views over content.
- Transitions show origin and destination ("this came from there") so users don't
  get lost.
- Shadows, blurs, and materials work together to signal "this is on top of that".

**Failure signals**: The screen feels flat, or the depth is cosmetic — every card
has the same shadow regardless of importance. Users don't know where they are in
the navigation stack.

### 4. Consistency
*Platform conventions reduce cognitive load.*

- Back swipes work. Pull-to-refresh works. Long-press opens context menus.
- Toolbar buttons live where iOS users expect them (top bar for page-level actions,
  bottom bar for primary actions).
- System fonts, not custom typefaces, unless there is a strong brand reason.
- Dark mode is automatic, not a separate theme.

**Failure signals**: You have to teach users how to use the app. Gestures conflict
with system gestures. The app "feels like an Android port".

### 5. Harmony (new in iOS 26)
*Every element belongs in the whole.*

- Concentric corners: inner corners are smaller than their container's radius.
  A 28pt card containing a 20pt button feels right; the same card with a 28pt
  button feels wrong.
- Materials at the same layer look alike. Primary controls match. Sheets and
  toolbars share material treatment.
- Motion shares a vocabulary. Don't mix snappy springs in one place with slow
  eases in another.
- Color accents come from a coherent palette, not a random accent wall.

**Failure signals**: Elements feel like separate apps stapled together. Radii don't
nest properly. Some components use glass, others use solid fills arbitrarily.

### 6. Dynamic Hierarchy (new in iOS 26)
*Chrome adapts to context.*

- Tab bars shrink on scroll and expand on reverse. Toolbars morph as users engage.
- Important controls stay accessible; secondary ones fade when content takes over.
- Full-screen modes hide chrome entirely; bringing it back is one tap or gesture.

**Failure signals**: The chrome is permanent, eating 20% of the screen even when
the user is reading. Controls shout for attention regardless of task.

---

## Visual Hierarchy in Practice

The eye scans an iOS screen in a predictable pattern: top-left → center → actions.
Your job is to route that scan.

### Hierarchy tools, in order of power

1. **Size** — Larger = more important.
2. **Weight** — Bold > Semibold > Regular; larger type can go lighter.
3. **Color contrast** — Ink color for critical; muted for secondary.
4. **Position** — Top-left is claimed before bottom-right.
5. **Density** — Surrounded by whitespace = elevated importance.
6. **Motion** — An element that appears draws more attention than one that was there.

Don't use more than 2–3 of these at once on the same element. A large, bold, red,
centered, animated element is an emergency signal — don't waste it on "Add Item".

### Hierarchy examples

**Financial dashboard header**
- Primary: Net balance number — 32pt bold, ink color, monospaced digits.
- Secondary: Period label ("March 2026") — 14pt medium, muted ink.
- Tertiary: Comparison ("+$340 vs last month") — 12pt regular, income green if
  positive, expense red if negative.

**List row**
- Primary: Merchant name — 16pt semibold.
- Secondary: Category + date — 12pt regular, muted.
- Tertiary: Amount — 16pt semibold, right-aligned, monospaced digits, tinted by sign.

---

## The Critique Rubric

Use this when asked to review a screen, PR, or design proposal. Be specific, ranked,
and actionable.

### Scoring (1–5 per axis)

| Axis | 1 | 3 | 5 |
|------|---|---|---|
| **Clarity** | Users don't know what this screen is for | Purpose clear after reading | Purpose obvious at first glance |
| **Hierarchy** | Everything competes | Primary action identifiable | Eye is guided in 2 seconds |
| **Legibility** | Fails Dynamic Type or contrast | Readable at default sizes | Readable at all Dynamic Type sizes, light + dark |
| **Motion** | Distracting or absent | Functional | Purposeful, respects reduce-motion, reinforces meaning |
| **Materials** | Misused (glass on content) | Reasonable | Liquid Glass reserved for chrome; depth intentional |
| **Density** | Too sparse or too dense | Acceptable | Balanced — content breathes, nothing is wasted |
| **Affordance** | Controls unclear | Mostly obvious | Every control reads as interactive with clear state |
| **Consistency** | Fights platform | Mostly native | Feels like it was made by Apple |
| **Accessibility** | Fails WCAG | Passes minimum | Full Dynamic Type range, VoiceOver excellent, 4.5:1 contrast |
| **Delight** | None | Functional | One earned moment of craft that rewards attention |

### Output structure

```markdown
## [Screen Name] — Design Review

**Purpose**: [One sentence]
**Overall**: [One sentence verdict]

### Rubric
| Axis | Score | Comment |
|------|-------|---------|
| Clarity | 3/5 | The primary action "Add transaction" is visually lighter than the filter pills above it, which aren't the main task. |
| Hierarchy | 2/5 | The page title, the total, and the three pills all compete for first attention. |
...

### Top 3 issues (ranked by user impact)
1. **[Title competes with total]** — The H1 "This Month" (24pt bold) is visually
   equivalent to the total ($2,431.50, 32pt bold). Since the total is what the
   user came for, reduce the title to 17pt semibold or move it above as a 12pt
   eyebrow label.
2. **[Add-transaction button is buried]** — The primary action for this screen is
   a text button tucked into the nav bar. Surface it as a floating action button
   at the bottom-right, matching FynAtlas's `FinanceFloatingActionButton`.
3. **[Chip row draws too much eye weight]** — Three selected-state pills each with
   shadows and strong tints read as primary content. Either reduce to a single
   segmented control, or drop to ghost chips until hovered/selected.

### Strengths worth keeping
- The net-position chart's scrubbing interaction is genuinely delightful.
- Category colors are used consistently with the rest of the app.
- Empty-state copy is warm and specific.

### Quick wins (cheap, high-impact)
- Swap the chip row for a `Menu` picker — saves vertical space.
- Replace the spinner on load with a card-skeleton.
- Add `.contentTransition(.numericText())` to the total.
```

### Giving critique well

- **Be specific**. "Feels cluttered" is useless. "These three chips, the title,
  and the total all have strong visual weight — pick two" is useful.
- **Rank by user impact**, not ease of fixing. Don't start with nitpicks.
- **Propose the fix**. Every criticism should point at the change.
- **Name strengths too**. People iterate faster when they know what not to break.
- **Call out tradeoffs** you'd accept vs. not. "I'd take a slower animation for
  better affordance" is honest.

---

## When to Break Rules

Rules are priors, not laws. You may break any principle if:

1. You can name the principle you're breaking.
2. You can articulate why the alternative is worse.
3. The user benefits, not the designer's ego.

Examples of earned rule-breaks:

- **Deviating from the system font**: Bear uses a custom serif for its reading
  experience — deference to content (reading feel) beats deference to platform.
- **Decorative animation on load**: Ivory's mascot bounce is pure delight, but it
  earned the right by being unique, brief, and once-per-session.
- **Non-standard navigation**: Arc's command-palette-first model works because Arc
  is a tool power-users learn — consistency with its own patterns beats consistency
  with Safari's.

If you can't name the rule and the exception's justification, you haven't earned
the break.

---

## Review Your Own Work

Before presenting any design, answer these five questions:

1. **If I removed the most ornamental element, would the design be worse?** If no,
   remove it.
2. **Does the primary action have the highest visual weight?** If no, fix it.
3. **Would this work if I gave it to someone at XXL Dynamic Type?** If no, fix it.
4. **Would I ship this to my mother?** If she'd ask how to use it, fix it.
5. **Did I add anything just because I know how?** If yes, cut it.
