# Accessibility

Accessibility is not a phase; it's the minimum bar. Every iOS app you ship must
work for users with low vision, blindness, motor impairments, vestibular
disorders, and cognitive differences. Not because Apple requires it — because
your users include these people.

The 2025 Apple Design Award for **Inclusivity** (Speechify) was earned by an app
that built its entire experience around Dynamic Type and VoiceOver. That is the
bar.

---

## The Accessibility Stack

iOS provides layered accessibility features. Know each and support them:

| Feature | What it does | Your responsibility |
|---------|-------------|---------------------|
| **Dynamic Type** | User scales text size | Use semantic type, design adaptive layouts |
| **VoiceOver** | Spoken UI for blind users | Label everything, group logically, provide hints |
| **Reduce Motion** | Disables decorative animation | Gate animations behind this setting |
| **Reduce Transparency** | Solidifies glass / materials | Provide solid fallbacks |
| **Increase Contrast** | Strengthens colors & borders | Don't override; your colors adapt automatically |
| **Smart Invert** | Invert colors while preserving images | Mark images with `.accessibilityIgnoresInvertColors` |
| **Bold Text** | Bolds system fonts system-wide | Use semantic type; let it flow through |
| **Button Shapes** | Shows outlines on all buttons | Use native `Button`; don't fight the outline |
| **Differentiate Without Color** | For colorblind users | Pair color with text/icon/shape |
| **Switch Control** | Alternative input | Ensure all interactions work via taps, not gestures only |
| **Voice Control** | Voice-driven UI | Label elements with spoken names users will say |

---

## Dynamic Type

### The rule
**Text should scale from XS to XXXL (accessibility sizes) without truncating or
overlapping.**

### Use semantic type

```swift
// WRONG — won't scale
Text("Net Balance")
    .font(.system(size: 17, weight: .semibold))

// RIGHT — scales with user settings
Text("Net Balance")
    .font(.headline)

// ALSO RIGHT — project token that uses Dynamic Type internally
Text("Net Balance")
    .font(.fynTitleMedium)
```

### Test at XXL

In simulator: **Settings → Accessibility → Display & Text Size → Larger Text →
enable "Larger Accessibility Sizes"** → slide to max.

Then verify:
- [ ] No text is truncated (`…`)
- [ ] No text overlaps other elements
- [ ] Layouts reflow (multi-line text becomes multi-line, horizontal groups
      wrap to vertical where needed)
- [ ] Buttons remain tappable
- [ ] Primary content is still visible above the fold

### Adaptive layouts

Use `ViewThatFits` to swap layouts at large sizes:

```swift
ViewThatFits(in: .horizontal) {
    HStack {
        Label("Income", systemImage: "arrow.down")
        Spacer()
        Text("$4,200")
    }
    VStack(alignment: .leading) {
        Label("Income", systemImage: "arrow.down")
        Text("$4,200")
    }
}
```

Or scale via `@ScaledMetric`:

```swift
struct MetricCard: View {
    @ScaledMetric private var iconSize: CGFloat = 28

    var body: some View {
        Image(systemName: "star")
            .frame(width: iconSize, height: iconSize)
    }
}
```

### Minimum font size
**11pt is the floor**. Text smaller than that is inaccessible. For stickers,
watermarks, or purely decorative text, anything goes — but users can't read it.

---

## VoiceOver

### What VoiceOver reads

For each element, VoiceOver speaks, in order:
1. **Label** — what it is
2. **Value** — current state (if applicable)
3. **Traits** — button / selected / header / etc.
4. **Hint** — what happens if you activate (if non-obvious)

### Labeling basics

```swift
// Native controls usually label themselves correctly
Button("Save") { }  // VoiceOver says: "Save. Button."

// Custom controls need explicit labels
Image(systemName: "heart.fill")
    .accessibilityLabel("Favorite")
    .accessibilityHint("Double tap to add to favorites")
```

### Values for dynamic elements

```swift
Slider(value: $volume, in: 0...1) { Text("Volume") }
    .accessibilityValue("\(Int(volume * 100)) percent")

FinanceProgressBar(progress: 0.64)
    .accessibilityLabel("Budget progress")
    .accessibilityValue("64 percent used")
```

### Grouping related elements

A transaction row has 4 text fields visually — VoiceOver should read it as one
unit, not four swipes.

```swift
HStack {
    icon
    VStack {
        Text("Starbucks")
        Text("Food • Today")
    }
    Spacer()
    Text("-$4.25")
}
.accessibilityElement(children: .combine)  // or .contain
.accessibilityLabel("Starbucks, Food, Today")
.accessibilityValue("negative $4.25")
```

Combination modes:
- `.combine` — flatten all children into one element
- `.contain` — keep children but make this element a container
- `.ignore` — VoiceOver skips this entirely (useful for decorative elements)

### Headers & landmarks

Mark headings with `.accessibilityAddTraits(.isHeader)`:

```swift
Text("Recent Activity")
    .font(.title2)
    .accessibilityAddTraits(.isHeader)
```

VoiceOver users can navigate by headers (swipe up/down with rotor).

### Reading order

SwiftUI tries to infer reading order from layout. If it's wrong, specify:

```swift
content
    .accessibilitySortPriority(1)  // higher = read first
```

Or use `.accessibilityElement(children: .contain)` and set custom children:

```swift
.accessibilityRepresentation {
    HStack {
        Text("Critical")
        Text("Warning")
    }
}
```

### Actions

Custom actions let VoiceOver users trigger swipe actions:

```swift
.accessibilityAction(named: "Delete") { delete() }
.accessibilityAction(named: "Archive") { archive() }
```

### Announcements

For events VoiceOver users would miss (transient toasts, background updates):

```swift
// On event
UIAccessibility.post(notification: .announcement, argument: "Transaction saved")
```

### Testing VoiceOver

**Real device**: Settings → Accessibility → VoiceOver → On.
**Simulator**: Use the Accessibility Inspector (Xcode → Open Developer Tool →
Accessibility Inspector) to audit each element.

Sweep through your screen:
1. Swipe right to move through all focusable elements
2. Check each element has a sensible label + value + hint
3. Check the order makes sense (top-to-bottom, left-to-right for English)
4. Verify custom actions work
5. Ensure images that aren't decorative have descriptions

---

## Color Contrast

### Minimums
- **Normal text**: 4.5:1 against background
- **Large text** (≥ 17pt bold or ≥ 20pt regular): 3:1
- **UI components & graphical objects**: 3:1
- **Focus indicators**: 3:1

### Testing
- **Xcode Accessibility Inspector** → Audit audits live contrast.
- **Online**: WebAIM Contrast Checker.
- **Stark (Figma/Sketch plugin)** — great for mocks.

### Don't rely on color alone

Users with colorblindness can't distinguish red vs green. Always pair:

```swift
// WRONG — color-only signaling
HStack {
    Text(transaction.amount)
        .foregroundStyle(transaction.isExpense ? .red : .green)
}

// RIGHT — color + sign + icon
HStack {
    Image(systemName: transaction.isExpense ? "arrow.down" : "arrow.up")
    Text(transaction.signedAmount)  // "-$4.25" or "+$100"
}
.foregroundStyle(transaction.isExpense ? .fynExpense : .fynIncome)
```

---

## Touch Targets

**Minimum 44 × 44 pt hit area**. Visual size can be smaller:

```swift
// Small icon, large hit area
Image(systemName: "xmark")
    .frame(width: 20, height: 20)      // Visual size
    .frame(width: 44, height: 44)      // Hit area
    .contentShape(Rectangle())          // Make entire frame tappable
    .onTapGesture { dismiss() }
```

For rows and cards, ensure the full row is tappable, not just the text:

```swift
Button(action: open) {
    TransactionRow(txn)
}
.buttonStyle(.plain)
.contentShape(Rectangle())
```

---

## Reduce Motion & Reduce Transparency

Covered in detail in `motion-and-haptics.md` and `liquid-glass.md`. Quick summary:

```swift
@Environment(\.accessibilityReduceMotion) var reduceMotion
@Environment(\.accessibilityReduceTransparency) var reduceTransparency

// Use these everywhere motion or translucency is decorative
```

---

## Bold Text & Increased Contrast

These flow through automatically if you use:
- Native controls (`Button`, `Toggle`, etc.)
- Semantic type (`.body`, `.headline`, etc.)
- System materials (`.regularMaterial`)
- Dynamic colors

You don't typically need custom handling. But verify visually with the settings
enabled.

---

## Smart Invert

Smart Invert inverts colors everywhere *except* where marked otherwise. Images,
logos, and color-critical UI should be excluded:

```swift
Image("app-logo")
    .accessibilityIgnoresInvertColors()
```

---

## Button Shapes

When users enable "Button Shapes", all button affordances get outlines. Don't
build custom buttons without outlines — they become invisible to these users.
Use `Button` with standard styles, or `ButtonStyle` that respects the setting.

---

## Localization & Accessibility Overlap

- **Don't hardcode strings in labels** — use `LocalizedStringKey`.
- **Don't assume word order** — "3 items" in some languages is "Items 3".
- **Date / currency / numbers** — always use formatters, never format manually.
- **Plurals** — use `String.LocalizationValue` with plural support.

---

## Checklist per Screen

Before claiming a screen accessible:

- [ ] Dynamic Type tested at XXL — no truncation/overlap
- [ ] VoiceOver swipe through — every element labeled; order correct
- [ ] Contrast verified (4.5:1 normal, 3:1 large)
- [ ] Color not the only differentiator
- [ ] Touch targets ≥ 44×44pt
- [ ] Reduce Motion: decorative animation disabled
- [ ] Reduce Transparency: solid fallback visible
- [ ] Headers marked with `.isHeader` trait
- [ ] Decorative images marked `.accessibilityHidden`
- [ ] Custom actions for swipe gestures
- [ ] Toasts/announcements post via `UIAccessibility.post`
- [ ] Strings are localized (`LocalizedStringKey`)

---

## Accessibility as Competitive Advantage

Accessibility improvements almost always improve the experience for *all*
users:
- Dynamic Type helps anyone reading on a small phone or in bright light.
- VoiceOver labels force you to write better UI copy.
- High contrast helps everyone outdoors.
- Reduce Motion helps anyone on public transit.

Designers who treat accessibility as a bonus ship worse products than designers
who treat it as the baseline. Treat it as the baseline.
