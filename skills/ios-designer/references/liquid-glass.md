# Liquid Glass — iOS 26 Technical & Design Reference

Liquid Glass is Apple's material language introduced at WWDC 2025, unifying iOS 26,
iPadOS 26, macOS Tahoe, watchOS 26, tvOS 26, and visionOS 26. It is the most
significant visual redesign since iOS 7.

**What it is**: A translucent, depth-aware material that refracts and reflects
surrounding content, adapts to light and dark appearance, and reacts to motion,
gestures, and content dynamically.

**What it is not**: A skin to apply everywhere. Liquid Glass is exclusively for the
navigation / control layer floating above content. Applying it to content itself
breaks the metaphor.

---

## Mental Model

Think of your interface in three layers:

1. **Content layer** — Lists, cards, images, text, media. Solid, grounded, the
   user's focus. *No glass.*
2. **Control layer** — Tab bars, toolbars, buttons, chips, FABs, pickers. Floats
   above content. *This is where glass lives.*
3. **Overlay layer** — Alerts, sheets, popovers, menus. Temporary surfaces. *Glass
   often, but with care for modal contrast.*

Every time you apply `.glassEffect`, ask: *am I in the control or overlay layer?*
If not, stop.

---

## The Core API

### Primary modifier

```swift
func glassEffect<S: Shape>(
    _ glass: Glass = .regular,
    in shape: S = DefaultGlassEffectShape,
    isEnabled: Bool = true
) -> some View
```

### Three variants

| Variant | When to use | Behavior |
|---------|-------------|----------|
| `.regular` | 95% of cases. Toolbars, buttons, tab bars, nav bars. | Medium transparency; adapts to any content beneath. |
| `.clear` | Small floating controls over vivid media (photos, video, maps). | High transparency; **requires** a dimming layer beneath for legibility. |
| `.identity` | Conditional disable — use when you want to suppress the effect in a view hierarchy. | No glass applied. |

### Shape options

```swift
.glassEffect(.regular, in: .capsule)                              // Default
.glassEffect(.regular, in: .circle)
.glassEffect(.regular, in: .rect(cornerRadius: 18))
.glassEffect(.regular, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
.glassEffect(.regular, in: .rect(cornerRadius: .containerConcentric))  // Auto-align
.glassEffect(.regular, in: .ellipse)
.glassEffect(.regular, in: CustomShape())                         // Any Shape conformer
```

**Concentric corners** (`.containerConcentric`) automatically align inner corners
with the window/container corners across device sizes. Use this when a glass
surface spans most of the screen width.

### Chainable modifiers

```swift
// Tinted (semantic color — primary action, state)
.glassEffect(.regular.tint(.accentColor))

// Tinted with reduced opacity (softer)
.glassEffect(.regular.tint(.purple.opacity(0.6)))

// Interactive (scaling, bounce, shimmer on press)
.glassEffect(.regular.interactive())

// Combined
.glassEffect(.regular.tint(.orange).interactive())
.glassEffect(.clear.interactive().tint(.blue))  // Order irrelevant
```

**Interactive behaviors (iOS):**
- Press scaling
- Bounce on release
- Shimmer on tap
- Touch-point illumination radiating to nearby glass
- Response to drag

Use `.interactive()` only on controls users touch. Applying it to static glass
creates false affordances.

---

## GlassEffectContainer

**Why it exists**: Glass cannot sample other glass. When two glass elements are
near each other, the second can't see through the first. The container provides a
shared sampling region that all child glass elements read from, solving this.

It also:
- Improves rendering performance via batched sampling
- Enables morphing transitions between glass shapes

### Basic usage

```swift
GlassEffectContainer {
    HStack(spacing: 20) {
        Button(action: edit) { Image(systemName: "pencil") }
            .frame(width: 44, height: 44)
            .glassEffect(.regular.interactive(), in: .circle)

        Button(action: erase) { Image(systemName: "eraser") }
            .frame(width: 44, height: 44)
            .glassEffect(.regular.interactive(), in: .circle)
    }
}
```

### With spacing (morphing threshold)

```swift
GlassEffectContainer(spacing: 40.0) {
    // Elements closer than 40pt morph into each other during transitions
    HStack {
        glassButton1
        glassButton2
    }
}
```

The `spacing` parameter is the morph distance. When glass elements are within this
range and change visibility/position, they fluidly merge and split like water
droplets.

---

## Morphing with glassEffectID

Enables smooth shape transitions when toggling glass elements in/out.

**Requirements:**
1. Elements must share a `GlassEffectContainer`.
2. Each element gets a `glassEffectID(_:in:)` in a shared `@Namespace`.
3. Visibility changes must be wrapped in `withAnimation`.

### Example: expanding FAB with child actions

```swift
struct ExpandableFAB: View {
    @State private var isExpanded = false
    @Namespace private var glassNS
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GlassEffectContainer(spacing: 30) {
            VStack(spacing: 16) {
                if isExpanded {
                    Button(action: addExpense) {
                        Label("Expense", systemImage: "minus.circle")
                    }
                    .glassEffect(.regular.interactive())
                    .glassEffectID("expense", in: glassNS)

                    Button(action: addIncome) {
                        Label("Income", systemImage: "plus.circle")
                    }
                    .glassEffect(.regular.interactive())
                    .glassEffectID("income", in: glassNS)
                }

                Button {
                    let animation: Animation? = reduceMotion
                        ? nil
                        : .spring(response: 0.4, dampingFraction: 0.72)
                    withAnimation(animation) {
                        isExpanded.toggle()
                    }
                } label: {
                    Image(systemName: isExpanded ? "xmark" : "plus")
                        .font(.title2.weight(.semibold))
                        .frame(width: 58, height: 58)
                }
                .glassEffect(.regular.tint(.accentColor).interactive(), in: .circle)
                .glassEffectID("trigger", in: glassNS)
            }
        }
    }
}
```

---

## Accessibility

Liquid Glass adapts automatically — you get this for free. But know what's happening:

| Setting | Effect |
|---------|--------|
| **Reduce Transparency** | Glass becomes more opaque / frosted. Increases contrast. |
| **Increase Contrast** | Stark colors, stronger borders around glass shapes. |
| **Reduce Motion** | Interactive effects (shimmer, bounce) muted; morphing becomes cross-fade. |
| **Tinted Mode** (iOS 26.1+) | User increases overall glass opacity system-wide. |

**You rarely need to override.** But you can read environment values:

```swift
@Environment(\.accessibilityReduceTransparency) var reduceTransparency
@Environment(\.accessibilityReduceMotion) var reduceMotion

var body: some View {
    MyControl()
        .glassEffect(reduceTransparency ? .identity : .regular)
}
```

When `.identity` is used, apply a solid-material fallback:

```swift
.glassEffect(.regular)
.background(reduceTransparency ? AnyShapeStyle(.regularMaterial) : AnyShapeStyle(.clear))
```

---

## Backward Compatibility

If your app must support iOS < 26, gate Liquid Glass and fall back to iOS 15+
materials:

```swift
extension View {
    @ViewBuilder
    func adaptiveGlass(cornerRadius: CGFloat = 18) -> some View {
        if #available(iOS 26, *) {
            self.glassEffect(.regular.interactive(), in: .rect(cornerRadius: cornerRadius))
        } else {
            self
                .background(.regularMaterial, in: .rect(cornerRadius: cornerRadius))
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
                )
        }
    }
}
```

**Performance caution**: Hoist `#available` checks to the view construction level.
Never put them inside tight rendering or scrolling loops.

**Material hierarchy on iOS 15–25** (use for graceful fallback):
- `.ultraThinMaterial` — subtle, content shows through
- `.thinMaterial`
- `.regularMaterial` — default, closest to "regular" glass
- `.thickMaterial`
- `.ultraThickMaterial` — nearly opaque

---

## Common Patterns

### Tab bar with glass

Native `TabView` gets glass automatically on iOS 26. Don't wrap it in custom glass.

```swift
TabView {
    DashboardView().tabItem { Label("Home", systemImage: "house") }
    TransactionsView().tabItem { Label("Activity", systemImage: "list.bullet") }
    SettingsView().tabItem { Label("Settings", systemImage: "gear") }
}
// Glass is automatic on iOS 26
```

### Floating action button

```swift
Button(action: addTransaction) {
    Image(systemName: "plus")
        .font(.title2.weight(.semibold))
        .foregroundStyle(.white)
        .frame(width: 58, height: 58)
}
.glassEffect(.regular.tint(.accentColor).interactive(), in: .circle)
.shadow(color: .accentColor.opacity(0.25), radius: 16, y: 6)
```

### Filter chip row

```swift
GlassEffectContainer(spacing: 8) {
    HStack(spacing: 8) {
        ForEach(filters) { filter in
            FilterChip(filter: filter, isSelected: selectedID == filter.id)
                .glassEffect(
                    selectedID == filter.id
                        ? .regular.tint(.accentColor.opacity(0.25)).interactive()
                        : .regular.interactive(),
                    in: .capsule
                )
                .onTapGesture { selectedID = filter.id }
        }
    }
    .padding(.horizontal)
}
```

### Controls over a photo (clear variant)

```swift
ZStack(alignment: .bottom) {
    Image("hero")
        .resizable()
        .scaledToFill()

    // Dimming layer — required under .clear
    LinearGradient(
        colors: [.clear, .black.opacity(0.4)],
        startPoint: .top,
        endPoint: .bottom
    )
    .frame(height: 120)

    HStack {
        Button(action: share) { Image(systemName: "square.and.arrow.up") }
            .padding(12)
            .glassEffect(.clear.interactive(), in: .circle)

        Button(action: favorite) { Image(systemName: "heart") }
            .padding(12)
            .glassEffect(.clear.interactive(), in: .circle)
    }
    .padding()
}
```

---

## Pitfalls & Anti-Patterns

### ❌ Glass on list rows

```swift
// WRONG
ForEach(transactions) { txn in
    TransactionRow(txn)
        .glassEffect()  // Breaks layering — rows are content
}
```

List rows are content. They should be solid surfaces with clear separators, not
floating glass panels.

### ❌ Glass on cards

```swift
// WRONG
FinanceCard {
    VStack { ... }
}
.glassEffect()  // Cards are content containers
```

### ❌ Glass everywhere

Applying glass to every button, every card, every row dilutes the effect until
nothing feels special. Reserve glass for the control layer where it earns its place.

### ❌ Clear variant without dimming

```swift
// WRONG — illegible over light content
Text("Share").glassEffect(.clear)
```

`.clear` requires vivid, dark-enough background content. Always pair with a dimming
gradient or use `.regular` instead.

### ❌ Forgetting containers

Adjacent glass elements without a container look muddy — they can't sample each
other. If you have multiple glass elements within ~40pt of each other, wrap them
in `GlassEffectContainer`.

### ❌ Using `interactive()` on static elements

`.interactive()` adds press animations. If the element isn't tappable, skip it —
otherwise you're promising affordance you don't deliver.

### ❌ Over-tinting

Tints should be *subtle semantic accents*, not paint. Opacity 0.15–0.6 is the
usable range. `.tint(.red)` at full opacity makes glass look like plastic.

---

## Testing Glass

Visual inspection matters here. Test each glass surface:

1. **Over light content** (list of white cards) — legible?
2. **Over dark content** (dark mode lists) — legible?
3. **Over vivid media** (photos) — consider `.clear` variant
4. **At XXL Dynamic Type** — does surrounding content push through correctly?
5. **With Reduce Transparency on** — still usable?
6. **With Increase Contrast on** — borders visible?
7. **Scrolling underneath** — does the glass sample update smoothly?
8. **Screen recordings on device** — shimmer and bounce look right?

Simulator rendering is imperfect for glass. Test on a physical device when
possible.

---

## Design Intent Summary

The reason Liquid Glass exists is to make the iOS interface feel *lighter and
more alive* without taking focus from content. It is Apple's response to a decade
of flat design — not a return to skeuomorphism, but a translation of physical
intuition (light, layering, depth) into a modern, minimal form.

When you use it well, users don't notice it. They notice that the app *feels
native*, *feels alive*, and *never gets in their way*.
