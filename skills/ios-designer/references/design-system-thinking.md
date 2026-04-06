# Design System Thinking

A design system is not a component library. It's a shared vocabulary that lets a
team — designers, engineers, product — make decisions that stay coherent across
hundreds of screens and dozens of features.

Every decision inside a design system should answer: **how do we stay
consistent without becoming rigid?**

---

## The Hierarchy

Good design systems layer from the most abstract to the most concrete. Each
layer rests on the one below.

```
Values        → "Calm, trustworthy, warm" (brand principles)
Primitives    → Raw values: #15223A, 16pt, 0.4s
Tokens        → Semantic names: fynInk, fynSpacingMD, fynDuration.standard
Components    → Composed: PrimaryButton, TransactionRow, MetricCard
Patterns      → Multi-component: EmptyState, FilterBar, InsightSection
Flows         → Multi-screen: Onboarding, AddTransaction, WeeklyReview
```

**The rule**: a change at a lower level cascades upward. If you redefine
`fynPrimary`, every button that uses it updates. If you redefine a button
component, every screen that uses it updates.

This is why we avoid hardcoding values inside screens — it breaks the cascade.

---

## Tokens

Tokens are the atomic unit of a design system. They're the bridge between
design intent and implementation.

### Token categories

| Category | Examples |
|----------|----------|
| **Color** | `fynPrimary`, `fynInk`, `fynSurface`, `fynIncome` |
| **Typography** | `fynTitleLarge`, `fynBody`, `fynMetricMedium` |
| **Spacing** | `fynSpacing.md`, `fynSpacing.lg` |
| **Radii** | `fynRadius.card`, `fynRadius.button` |
| **Strokes** | `fynStroke.hairline`, `fynStroke.standard` |
| **Shadows** | `fynElevation.card`, `fynElevation.modal` |
| **Duration** | `fynDuration.fast`, `fynDuration.standard` |
| **Easing** | `fynCurve.spring`, `fynCurve.easeOut` |
| **Z-index** | `fynZ.sheet`, `fynZ.toast` |
| **Breakpoints** | `fynBreakpoint.compact`, `fynBreakpoint.regular` |

### Semantic vs. literal naming

**Literal** (what it is): `blue500`, `gray800`, `16pt`, `0.5s`

**Semantic** (what it means): `fynPrimary`, `fynInkMuted`, `fynSpacingMD`,
`fynDuration.standard`

**Always use semantic names in the UI layer.** Literal names are fine as a
private implementation detail, but screens and components should reference
semantic tokens.

Why: semantic tokens survive redesigns. When the brand color changes from blue
to teal, you update `fynPrimary` once. If screens reference `blue500`, you're
hunting through the codebase.

### Role-based color is the gold standard

Never name a color by its hue. Name it by its role:

```swift
// WRONG
static let tealPrimary: Color
static let tealDark: Color
static let lightGray: Color

// RIGHT
static let fynPrimary: Color
static let fynPrimaryVariant: Color
static let fynInkMuted: Color
```

Then roles remain stable even if the actual color changes across themes or over
time.

---

## Components

Components are reusable UI building blocks that encapsulate tokens + behavior +
accessibility.

### What makes a good component

1. **Does one thing well.** A `PrimaryButton` is a primary button. It doesn't
   have 8 variants controlled by booleans.
2. **Enforces the design system.** It uses tokens internally. Consumers can't
   pass in `Color.red` — they pass a semantic role (`.destructive`).
3. **Handles its own accessibility.** Labels, hints, traits, touch targets —
   all correct by default.
4. **Handles its own states.** Default, pressed, disabled, loading — the
   component owns these.
5. **Has a stable API.** Adding parameters is OK; removing or renaming is a
   breaking change.

### Component contracts

Define a clear contract — what's required, what's optional, what's forbidden.

```swift
struct FynButton: View {
    enum Variant { case primary, secondary, tertiary, destructive }
    enum Size { case compact, regular, large }

    let title: String
    var icon: String? = nil
    var variant: Variant = .primary
    var size: Size = .regular
    var isLoading: Bool = false
    var isEnabled: Bool = true
    let action: () -> Void

    // Not exposed: color, font, padding — those are derived from variant + size
}
```

Consumers specify **intent** (destructive, large), not **implementation** (red,
18pt).

### Composition over configuration

If a component has 10 boolean flags, split it. See the transaction row example:
`CompactTransactionRow`, `FullTransactionRow`, `SelectableTransactionRow` are
clearer than one row with `showCategory`, `compact`, `selectable`, `showDate`
flags.

### The "three use" rule

Don't pull something into the design system after seeing it once. Wait until
you've built it three times. The third instance tells you the real shape of
the abstraction.

Premature abstraction is worse than copy-paste.

---

## Patterns

Patterns are multi-component assemblies that solve a recurring design problem.
Examples from a finance app:

- **Empty state** = illustration + title + body + CTA
- **Filter bar** = horizontal scrolling chips + clear-all button
- **Insight card** = icon + title + body + action row
- **Metric grid** = 2-up or 3-up grid of stat cards
- **Section header with action** = title + subtitle + trailing button

Document patterns so new designers and engineers reach for them first, instead
of reinventing.

---

## Theming & Modes

### Light & Dark

Every token should have a light and dark value. The app should support both;
users expect it on iOS.

Design dark mode from scratch — don't invert light mode. Dark mode often needs:
- Softer backgrounds (not pure black)
- Brighter accent colors (saturation doesn't read as well on dark)
- Higher shadow opacity OR replaced with borders
- Subtle tint/tone on cards (not pure gray)

### High contrast

When the user enables Increase Contrast, tokens should resolve to higher-contrast
values. UIKit does this automatically if you use dynamic colors.

### Potential future themes

If you ever want brand variants (e.g., Premium theme, holiday theme), role-based
tokens make this trivial. Add a theme dimension; the UI layer doesn't care.

---

## Documentation

A design system without documentation is a collection of files. Every token and
component needs:

1. **Name** — `fynTitleLarge`
2. **Description** — "Primary screen title, used once per screen at the top"
3. **Values** — 22pt, Rounded, Semibold, monospacedDigit
4. **Example** — code snippet + screenshot
5. **Don't use for** — "Don't use for section headers; use fynTitleMedium"

Options for documenting:
- **Storybook-for-SwiftUI**: preview catalogs in the app
- **Figma**: source of truth for designers
- **Markdown reference files**: in the repo, next to the code

The best systems have all three, with Figma and Xcode kept in sync.

---

## Evolution & Governance

Design systems rot without stewardship. Common failure modes:
- Designers add one-off tokens for a single screen.
- Engineers hardcode values "just this once".
- Variants pile up because no one deprecates old ones.

### Light-touch governance

For small teams:
- **One owner** (designer or engineer) with veto power on new tokens/components.
- **Design review** before merging new components.
- **Token additions require justification** — "Why doesn't existing X work?"
- **Deprecation process**: mark deprecated, migrate callers, remove in next major.

### Signs of rot

- 3+ tokens with overlapping values (`fynSpacing.md`, `fynSpacing.medium`,
  `fynDefault.padding` all = 16)
- Components that duplicate each other (`Card`, `RoundedCard`, `SurfaceCard`)
- Screens with many one-off hex codes
- Design tokens present but engineers bypassing them

Fix by consolidation + migration, not by adding more tokens.

---

## FynAtlas Design System

FynAtlas already has a well-organized design system. Know these modules:

- **`FynAtlasColor.swift`** — semantic colors with light/dark dynamic adaptation
- **`FynAtlasTypography.swift`** — typography scale using `.system(design: .rounded)`
  with `monospacedDigit()` for financial metrics
- **`FynAtlasSpacing.swift`** — `FynSpacing`, `FynSize`, `FynStroke`, `FynRadius`
- **`FynAtlasComponents.swift`** — `FinanceCard`, `FinanceChip`, `FinanceMetricTile`,
  `FinanceProgressBar`, etc.
- **`FinanceSceneBackground.swift`** — app-wide gradient canvas with blurred halos

When designing for FynAtlas:
1. **Check if a token exists before creating one.**
2. **Use existing Finance* components before building custom views.**
3. **If a component doesn't fit, consider adding a variant** (e.g., a new
   FinanceCard style) before writing a one-off.
4. **New tokens should fit the `fyn*` naming pattern** and use dynamic
   color/type.

FynAtlas uses SF Rounded throughout — this is a brand choice and should be
preserved. It conveys approachability, which matters in finance apps that could
otherwise feel cold.

---

## Design System Review Checklist

Before claiming a design system contribution is done:

- [ ] New colors use `dynamicColor(lightHex:darkHex:)` with both modes designed
- [ ] New type tokens use semantic roles, not hardcoded sizes
- [ ] New spacing values snap to the scale (no arbitrary 13pt)
- [ ] New components use existing tokens internally
- [ ] Components handle loading, empty, error, disabled states
- [ ] Components pass accessibility audit (labels, touch targets, contrast)
- [ ] Previews exist for all major states (default, dark, XXL Type)
- [ ] Documentation entry written (what it is, when to use, when not)

---

## Reference Reading

- **Material Design 3** — https://m3.material.io/ — excellent systems thinking
  even for iOS designers.
- **Apple HIG — Designing for iOS** — https://developer.apple.com/design/human-interface-guidelines/
- **Nathan Curtis** on design systems — one of the clearest voices on tokens,
  components, and governance.
- **Refactoring UI** (Adam Wathan, Steve Schoger) — practical lessons that
  survive translation to SwiftUI.
- **Design Systems Handbook** (InVision) — free, solid fundamentals.
