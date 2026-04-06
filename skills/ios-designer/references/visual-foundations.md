# Visual Foundations — Color, Typography, Spacing, Iconography

This is the toolkit. You use it every time you design an iOS interface. Every
token has a job; every choice communicates.

---

## Color

### The role-based model

Never name colors by hue ("blue300"). Name them by **semantic role** — what the
color means in the interface. Roles survive theme changes and design refreshes;
hue names don't.

**Minimum role taxonomy for an iOS app:**

| Role | Purpose | Example |
|------|---------|---------|
| **Primary** | Brand accent, primary CTAs, selected states | `fynPrimary` (blue) |
| **Primary variant** | Hover/pressed, gradients of primary | `fynPrimaryVariant` |
| **On-primary** | Text/icons on primary surfaces | White |
| **Background** | App-wide canvas | `fynBackgroundLight/Dark` |
| **Surface** | Cards, sheets, containers | `fynSurfacePrimary` |
| **Surface elevated** | Raised/focused containers | `fynSurfaceElevated` |
| **Ink (text primary)** | Main body text, numbers | `fynInk` |
| **Ink muted** | Secondary text, labels | `fynInkMuted` |
| **Ink tertiary** | Timestamps, least-important text | `fynInkTertiary` |
| **Stroke** | Borders, dividers | `fynStroke` |
| **Status: success / warning / error / info** | State signaling | `fynSuccess`, `fynWarning`, `fynError`, `fynInfo` |
| **Domain colors** | Finance-specific: income / expense / net | `fynIncome`, `fynExpense`, `fynNet` |
| **Category colors** | User-facing categorization | `fynCategoryFood`, etc. |

### Light + Dark mode

Every surface and text color must adapt to dark mode. Don't retrofit dark mode —
design with both modes in mind from the start.

```swift
extension Color {
    static func dynamicColor(lightHex: UInt, darkHex: UInt) -> Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(hex: darkHex)
                : UIColor(hex: lightHex)
        })
    }
}

static let fynInk = dynamicColor(lightHex: 0x15223A, darkHex: 0xF3F7FF)
```

**Dark mode is not inverted light mode.** Rules of thumb:

- Light mode: near-white backgrounds, dark ink (~15% lightness on text).
- Dark mode: near-black backgrounds (~5–10% lightness), soft off-white ink (~95%).
- Avoid pure black `#000000` and pure white `#FFFFFF` as primary surfaces — they
  create harsh contrast. Use `#0E1623` / `#F3F7FF` or similar.
- Shadows are softer in dark mode (lower opacity) or replaced with subtle borders.
- Brand colors may need a slightly brighter variant in dark mode for legibility.

### Contrast requirements

WCAG minimums for iOS apps:
- **Normal text** (< 17pt regular, < 14pt bold): **4.5:1** contrast against background
- **Large text** (≥ 17pt bold or ≥ 20pt regular): **3:1**
- **UI components + graphical objects**: **3:1**

Test with a contrast checker (WebAIM, Stark, Xcode's Accessibility Inspector).
If something fails, first try increasing the text weight or size before changing
hue.

### Domain colors for finance (example)

FynAtlas semantic finance colors:
- **Income** — muted green (`#36B487`) — positive cash flow
- **Expense** — warm red (`#F06B68`) — outflow
- **Net** — purple (`#8A6CFF`) — combined position
- **Transfer** — neutral gray — moves between accounts

Never use red/green alone to communicate positive/negative. Always pair with:
- A sign (`+$340` / `-$120`)
- An icon
- Text labels

This is critical for colorblind users.

### Category colors

When you need many distinct colors (categories, tags, charts):
- Pull from a **fixed palette** — never let users type hex codes.
- **Maintain perceptual distance** — avoid having two colors that only differ by
  hue (e.g., green + teal). Vary lightness too.
- **Name them stably** — `fynCategoryFood` not `orange1`.
- Target **12 distinct colors max**. Beyond that, icons do more work than hue.

---

## Typography

### System fonts

iOS ships with a full type family. Use them. Don't ship custom fonts without a
reason that survives scrutiny.

| Font | When to use |
|------|-------------|
| **SF Pro** | Default for everything. Neutral, optimized per size. |
| **SF Pro Rounded** | Warmer, friendlier. Good for finance, consumer apps, onboarding. |
| **SF Pro Display** | Auto-selected by the system at large sizes (>19pt). |
| **SF Pro Text** | Auto-selected at body sizes. |
| **SF Mono** | Code, terminals, keyboard shortcuts — rarely for body text. |
| **New York** (serif) | Editorial content, reading experiences. |

SwiftUI picks Display vs Text automatically when you use `.system`.

### The type scale

Apple's Dynamic Type scale maps semantic roles to adjustable sizes. **Always use
the semantic role, not hard-coded points**, so the text scales with user settings.

| Role | Default pt | Weight | Use for |
|------|-----------|--------|---------|
| `.largeTitle` | 34 | Regular | Top-of-page hero titles |
| `.title` | 28 | Regular | Primary page titles |
| `.title2` | 22 | Regular | Section headers |
| `.title3` | 20 | Regular | Sub-section headers |
| `.headline` | 17 | Semibold | List row titles, emphasized body |
| `.body` | 17 | Regular | Default paragraph text |
| `.callout` | 16 | Regular | Slightly smaller body, captions with punch |
| `.subheadline` | 15 | Regular | Secondary body, captions |
| `.footnote` | 13 | Regular | Meta info, disclaimers |
| `.caption` | 12 | Regular | Smallest acceptable — timestamps, labels |
| `.caption2` | 11 | Regular | Use sparingly — legibility floor |

### Project-specific type tokens

Many apps define their own semantic scale on top of system roles. If the project
has tokens (e.g., FynAtlas's `.fynTitleLarge`, `.fynBodyMedium`, `.fynMetricMedium`),
use them. Don't mix system roles and project tokens in the same view.

### Monospaced digits

Always use monospaced digits for:
- Currency amounts in lists / tables
- Timers, counters
- Any number whose width changes as the value changes (prevents layout jitter)

```swift
Text("$1,234.56")
    .font(.system(size: 18, weight: .semibold, design: .rounded).monospacedDigit())
```

Or project tokens like `.fynMetricMedium`.

### Line height, kerning, alignment

- **Line height**: SwiftUI's default is good. Only override for display-size type
  where you need tighter leading.
- **Kerning**: Don't manually track system fonts — Apple's optical kerning is
  calibrated per size.
- **Alignment**: Left-aligned by default. Never center-align long body text. Use
  center for single-line titles, badges, stats.
- **Text wrap / truncation**: Prefer `.lineLimit(2)` with `.minimumScaleFactor(0.8)`
  for titles; prefer soft wrapping for body; never truncate critical info silently.

### Numeric content transitions

When a number changes (counters, live balances), animate it:

```swift
Text("$\(balance, format: .currency(code: "USD"))")
    .font(.fynMetricLarge)
    .contentTransition(.numericText())
```

This produces a smooth digit-tumbling effect instead of a pop.

---

## Spacing & Layout

### A consistent spacing scale

Pick a scale and stick to it. Common scale: **4, 8, 12, 16, 20, 24, 32, 48, 64**.
Project tokens often map to names:

```swift
enum FynSpacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 20
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
    static let xxxl: CGFloat = 48
}
```

**Rules**:
- Never use arbitrary values (`.padding(17)`). Snap to the scale.
- Inner padding is typically smaller than outer spacing.
- Grid gaps = 12–16pt for cards, 8pt for list items, 24–32pt between sections.

### Safe areas & insets

- Respect `.safeAreaInset` for system bars (notches, home indicator).
- Use `.safeAreaPadding` to add content padding that respects safe areas.
- For full-bleed backgrounds: `.ignoresSafeArea()` on the background, not the
  content.

### Touch targets

**Minimum 44 × 44 pt**. Every interactive element. No exceptions. If an icon is
smaller visually, its hit area must still be 44pt — use `.contentShape(.rect)` or
`.frame(minWidth: 44, minHeight: 44)`.

### Corner radii

Use the concentric-corners rule: inner radii should be smaller than their
containing radii, such that the gap from container edge to inner element is
equal on all sides. If a card has 28pt radius and 20pt padding, an inner element
with 8pt radius is correct (28 - 20 = 8).

Common project tokens:
- Card: 24–28pt
- Sheet/modal: 24pt (system default for sheets)
- Pill/chip: 18pt or full capsule
- Button: 14–20pt
- Small icon container: 10–12pt
- Input field: 14–18pt

---

## SF Symbols

SF Symbols is a library of 6,900+ symbols integrated with SF Pro. Use them for
all interface iconography unless your app has a custom-icon design system.

### Weights (9 total)

```
Ultralight · Thin · Light · Regular · Medium · Semibold · Bold · Heavy · Black
```

Match symbol weight to the surrounding text weight. If your label is `.semibold`,
the icon should also be `.semibold`.

```swift
Label("Save", systemImage: "checkmark.circle.fill")
    .font(.body.weight(.semibold))  // Applies to both label and symbol
```

### Scales (3 total)

- `.small` — dense UI, chips
- `.medium` — default
- `.large` — primary action icons, heroes

```swift
Image(systemName: "arrow.up.right.circle.fill")
    .imageScale(.large)
```

### Rendering modes

```swift
Image(systemName: "person.fill")
    .symbolRenderingMode(.hierarchical)  // Tint variations within one color
    .foregroundStyle(.blue)

Image(systemName: "sun.max.fill")
    .symbolRenderingMode(.multicolor)    // Apple's curated multi-tint

Image(systemName: "bell.fill")
    .symbolRenderingMode(.palette)       // Custom colors per layer
    .foregroundStyle(.red, .white)
```

**When to use each**:
- **Monochrome** (default) — most UI, inherits `.foregroundStyle`.
- **Hierarchical** — adds subtle depth within a single hue. Great for list icons
  at rest.
- **Multicolor** — Apple-curated (e.g., weather, calendars). Instant visual warmth
  but less brand-consistent.
- **Palette** — custom multi-tone; use for brand accents or category badges.

### Animations (SF Symbols 7, iOS 26+)

SF Symbols now animates with `.symbolEffect`:

```swift
Image(systemName: "heart.fill")
    .symbolEffect(.bounce, value: likeCount)

Image(systemName: "bell.badge")
    .symbolEffect(.pulse, options: .repeating, isActive: hasNotification)

Image(systemName: "arrow.clockwise")
    .symbolEffect(.rotate, isActive: isLoading)
```

Common effects: `.bounce`, `.pulse`, `.rotate`, `.scale`, `.variableColor`,
`.appear`, `.disappear`.

### Variable Draw (SF Symbols 7)

Symbols that support variable draw can show progress:

```swift
Image(systemName: "progress.indicator")
    .symbolEffect(.variableDraw, value: progress)
```

### Semantic choice

Pick the symbol that **means** the thing. `"plus"` to add, `"pencil"` to edit,
`"trash"` to delete. Don't use a hammer icon because it looks cool — users parse
icons through learned semantics.

---

## Depth & Shadows

Shadows communicate elevation. Don't drop the same shadow on everything.

### Shadow hierarchy

| Level | Use for | Shadow |
|-------|---------|--------|
| **0** (flat) | List rows, text, inline icons | None |
| **1** | Cards at rest | `radius: 4, y: 1, opacity: 0.04` |
| **2** | Raised cards, floating elements | `radius: 12, y: 4, opacity: 0.06` |
| **3** | Sheets, active FABs | `radius: 20, y: 8, opacity: 0.08` |
| **4** | Modals, overlays | `radius: 32, y: 16, opacity: 0.12` |

In dark mode, shadows often need **higher opacity** (0.20–0.40) to remain visible.
Alternatively, use a subtle border instead of a shadow in dark mode.

### Materials vs shadows

On iOS 26+, prefer materials (`.ultraThinMaterial`, etc.) or Liquid Glass for
depth on the control layer. Reserve shadows for content-layer elevation where
materials don't fit.

---

## Backgrounds

### Solid surfaces

Good default. Use for content-heavy screens where clarity beats visual flair.

### Gradient canvases

A subtle multi-stop gradient can give an app emotional tone without being loud.
Finance apps often use a cool top-to-bottom gradient + blurred color halos to
feel calm and premium (see FynAtlas's `FinanceSceneBackground`).

```swift
LinearGradient(
    colors: [Color.fynCanvasTopLight, Color.fynCanvasBottomLight],
    startPoint: .top,
    endPoint: .bottom
)
.overlay(
    Circle()
        .fill(Color.fynHaloPrimary.opacity(0.18))
        .frame(width: 300, height: 300)
        .blur(radius: 110)
        .offset(x: -170, y: -280)
)
.overlay(
    Circle()
        .fill(Color.fynHaloSecondary.opacity(0.12))
        .frame(width: 240, height: 240)
        .blur(radius: 100)
        .offset(x: 190, y: -120)
)
.ignoresSafeArea()
```

### Aurora / mesh gradients

SwiftUI now supports mesh gradients (iOS 18+) for complex multi-color washes:

```swift
MeshGradient(
    width: 3, height: 3,
    points: [
        [0, 0], [0.5, 0], [1, 0],
        [0, 0.5], [0.5, 0.5], [1, 0.5],
        [0, 1], [0.5, 1], [1, 1]
    ],
    colors: [
        .blue, .purple, .pink,
        .cyan, .white, .orange,
        .indigo, .teal, .red
    ]
)
```

Use sparingly — on a hero screen or onboarding. Never as every-screen wallpaper.

---

## Putting it All Together: A Checklist

Before you call visual design "done":

- [ ] All colors come from semantic tokens, not hex codes inline
- [ ] All text uses Dynamic Type roles or project tokens
- [ ] All spacing snaps to the project scale
- [ ] Touch targets are ≥ 44 × 44 pt
- [ ] Corner radii are concentric (inner < outer − padding)
- [ ] SF Symbols match surrounding text weight
- [ ] Dark mode is tested, not inferred
- [ ] Contrast is ≥ 4.5:1 (normal) / 3:1 (large)
- [ ] Monetary / numeric values use monospaced digits
- [ ] Shadows follow a coherent elevation hierarchy
