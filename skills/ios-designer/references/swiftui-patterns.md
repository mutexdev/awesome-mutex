# SwiftUI Patterns

SwiftUI is the lingua franca of modern iOS design implementation. Good design
thinking produces good SwiftUI; good SwiftUI produces designs that feel native.

This reference is opinionated: it's the subset of SwiftUI idioms you need for
design-quality work.

---

## View Composition

### Prefer small, composable views

A 300-line body is a smell. Break it into sub-views:

```swift
struct DashboardView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                DashboardHeader()
                NetPositionCard()
                MonthSummary()
                CategoryBreakdown()
                RecentActivity()
            }
            .padding()
        }
        .financeSceneBackground()
    }
}
```

### Use `@ViewBuilder` for conditional content

```swift
@ViewBuilder
private var statusBadge: some View {
    if budget.isOverSpent {
        Label("Over budget", systemImage: "exclamationmark.triangle.fill")
            .foregroundStyle(.fynError)
    } else if budget.isNearing {
        Label("Near limit", systemImage: "exclamationmark.circle")
            .foregroundStyle(.fynWarning)
    } else {
        Label("On track", systemImage: "checkmark.circle")
            .foregroundStyle(.fynSuccess)
    }
}
```

### Composition over configuration

Instead of one view with 10 Boolean flags, make several small views:

```swift
// WRONG — over-configured
TransactionRow(
    transaction: txn,
    showCategory: true,
    showDate: true,
    showAmount: true,
    compact: false,
    selectable: true
)

// RIGHT — specialized views
CompactTransactionRow(txn)
FullTransactionRow(txn)
SelectableTransactionRow(txn, isSelected: ...)
```

---

## State Management

SwiftUI offers several property wrappers — use the minimum that works.

| Wrapper | Use for | Scope |
|---------|---------|-------|
| `@State` | Private to one view | Single view |
| `@Binding` | Pass `@State` down to children | View + children |
| `@StateObject` | Create and own an observable | Single view (lifetime) |
| `@ObservedObject` | Receive a shared observable | View receives reference |
| `@EnvironmentObject` | Inject across view tree | Descendants of injector |
| `@Environment` | Read SwiftUI environment values | System-provided |
| `@Observable` (iOS 17+) | Modern observable macro | Classes; observe changes |
| `@State` with `@Observable` | Own an observable class | Single view |

### Modern observable pattern (iOS 17+)

```swift
@Observable
final class DashboardViewModel {
    var balance: Decimal = 0
    var isLoading = false
    var error: String?

    func load() async { ... }
}

struct DashboardView: View {
    @State private var viewModel = DashboardViewModel()

    var body: some View {
        content.task { await viewModel.load() }
    }
}
```

Use `@Observable` classes for anything with business logic; keep view state
(`isExpanded`, `showFilter`) as `@State` on the view.

### Avoid state explosions

If you have 8 `@State` properties, the view's doing too much. Pull into a
`@Observable` class or split into sub-views.

---

## Modifiers — Order Matters

Modifiers apply in order. The classic gotcha: `.padding` and `.background`.

```swift
// Padding OUTSIDE the background
Text("Hello")
    .padding()
    .background(.blue)  // Blue extends to outer padding

// Padding INSIDE the background
Text("Hello")
    .background(.blue)  // Blue only behind text
    .padding()
```

General rule: **visual modifiers → sizing modifiers → layout modifiers**.

```swift
Text("$1,234.50")
    .foregroundStyle(.fynInk)           // Visual
    .font(.fynMetricLarge)               // Visual
    .frame(maxWidth: .infinity)          // Sizing
    .padding(.horizontal, 16)            // Layout
    .padding(.vertical, 14)              // Layout
    .background(Color.fynSurfacePrimary, in: .rect(cornerRadius: 20))
```

### Common modifier ordering gotchas

- `.foregroundStyle` should come before shape backgrounds.
- `.frame(maxWidth: .infinity)` on `Text` before `.background` or the background
  only covers the text.
- `.clipShape(...)` before `.shadow(...)`, or the shadow gets clipped.
- `.padding()` before `.background(.rect(...))`, so the background fills the
  padded area.

---

## Layout Containers

### `HStack` / `VStack` / `ZStack`
Default primitives. Use when you want explicit stacking.

### `Grid` (iOS 16+)
For table-like layouts where column widths should align:

```swift
Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 8) {
    GridRow {
        Text("Income").foregroundStyle(.fynInkMuted)
        Text("$4,200").bold().gridColumnAlignment(.trailing)
    }
    GridRow {
        Text("Expenses").foregroundStyle(.fynInkMuted)
        Text("$2,100").bold().gridColumnAlignment(.trailing)
    }
}
```

### `LazyVGrid` / `LazyHGrid`
For large collections that need to wrap:

```swift
LazyVGrid(
    columns: [GridItem(.adaptive(minimum: 132), spacing: 12)],
    spacing: 12
) {
    ForEach(metrics) { metric in
        MetricCard(metric)
    }
}
```

### `ScrollView`
Use for anything longer than the screen. Pair with `LazyVStack` for long lists
(not `VStack` — lazy means only visible items are rendered).

### `List`
For native-feeling lists with swipe actions, separators, and scrolling:

```swift
List(transactions) { txn in
    TransactionRow(txn)
        .swipeActions(edge: .trailing) {
            Button("Delete", role: .destructive) { delete(txn) }
        }
}
.listStyle(.plain)
.listRowBackground(Color.clear)
```

---

## Sizing & Frames

### Common patterns

```swift
// Fill available width
.frame(maxWidth: .infinity)

// Fill available width, align left
.frame(maxWidth: .infinity, alignment: .leading)

// Fixed width
.frame(width: 60)

// Minimum hit area (44pt rule)
.frame(minWidth: 44, minHeight: 44)

// Cap width on iPad
.frame(maxWidth: 680)
```

### Adaptive layouts

```swift
// Horizontal on wide screens, vertical on narrow
ViewThatFits(in: .horizontal) {
    HStack { content }
    VStack { content }
}

// Based on size class
@Environment(\.horizontalSizeClass) var hSizeClass

var body: some View {
    if hSizeClass == .regular {
        HStack { ... }  // iPad / landscape
    } else {
        VStack { ... }  // iPhone portrait
    }
}
```

---

## Common UI Patterns

### Card with icon + text

```swift
HStack(spacing: 12) {
    Circle()
        .fill(Color.fynPrimary.opacity(0.14))
        .frame(width: 44, height: 44)
        .overlay {
            Image(systemName: "arrow.up.right")
                .foregroundStyle(Color.fynPrimary)
        }

    VStack(alignment: .leading, spacing: 2) {
        Text("Paycheck")
            .font(.fynTitleSmall)
            .foregroundStyle(Color.fynInk)
        Text("Direct deposit")
            .font(.fynBodySmall)
            .foregroundStyle(Color.fynInkMuted)
    }

    Spacer()

    Text("+$4,200")
        .font(.fynMetricMedium)
        .foregroundStyle(Color.fynIncome)
}
.padding(16)
.background(
    RoundedRectangle(cornerRadius: 20, style: .continuous)
        .fill(Color.fynSurfacePrimary)
)
```

### Metric pill / stat card

```swift
VStack(alignment: .leading, spacing: 6) {
    Label("Income", systemImage: "arrow.down.circle")
        .font(.fynLabelMedium)
        .foregroundStyle(Color.fynInkMuted)

    Text("$4,200")
        .font(.fynMetricMedium)
        .foregroundStyle(Color.fynInk)
        .contentTransition(.numericText())
}
.frame(maxWidth: .infinity, alignment: .leading)
.padding(14)
.background(
    RoundedRectangle(cornerRadius: 18, style: .continuous)
        .fill(Color.fynSurfaceSecondary)
)
```

### Section header with action

```swift
HStack(alignment: .firstTextBaseline) {
    VStack(alignment: .leading, spacing: 4) {
        Text("Recent Activity")
            .font(.fynTitleLarge)
        Text("Last 7 days")
            .font(.fynBodySmall)
            .foregroundStyle(Color.fynInkMuted)
    }
    Spacer()
    Button("See all") { }
        .font(.fynLabelMedium)
        .foregroundStyle(Color.fynPrimary)
}
```

### Empty state

```swift
VStack(spacing: 16) {
    Circle()
        .fill(Color.fynSurfaceElevated)
        .frame(width: 74, height: 74)
        .overlay {
            Image(systemName: "tray")
                .font(.system(size: 36, weight: .semibold))
                .foregroundStyle(Color.fynPrimary)
        }

    VStack(spacing: 6) {
        Text("No transactions yet")
            .font(.fynTitleLarge)
        Text("Add your first transaction to start tracking your spending.")
            .font(.fynBodyMedium)
            .foregroundStyle(Color.fynInkMuted)
            .multilineTextAlignment(.center)
            .frame(maxWidth: 280)
    }

    Button(action: addTransaction) {
        Text("Add Transaction")
            .font(.fynLabelLarge)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
    }
    .background(
        LinearGradient(
            colors: [Color.fynPrimary, Color.fynPrimaryVariant],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        ),
        in: .rect(cornerRadius: 18)
    )
}
.padding(20)
```

---

## Performance

Design choices have performance consequences. Avoid these in rendering loops:

### ❌ Shadows on scrolling items
Every shadow is a separate rasterization. On a 100-item list, this stutters.

**Fix**: Apply shadow to the container, not each item. Or use a subtle border.

### ❌ `.background(GeometryReader { ... })` on every item
`GeometryReader` breaks view identity. In lists, this causes scroll jank.

**Fix**: Use `PreferenceKey` or newer sizing APIs.

### ❌ Large `ForEach` without identity
`ForEach` needs stable IDs to diff efficiently.

```swift
// WRONG
ForEach(items, id: \.self) { ... }  // if items aren't Hashable+unique

// RIGHT
ForEach(items) { ... }  // if Item: Identifiable
```

### ❌ Heavy computation in `body`
`body` runs many times per frame. Compute outside.

```swift
// WRONG
var body: some View {
    Text(heavyFormatter.format(value))  // runs every redraw
}

// RIGHT
let formatted = heavyFormatter.format(value)  // compute once in VM
var body: some View {
    Text(formatted)
}
```

### ✅ Use `LazyVStack` / `LazyVGrid` for long content

```swift
ScrollView {
    LazyVStack {
        ForEach(transactions) { TransactionRow($0) }
    }
}
```

### ✅ `.drawingGroup()` sparingly
For complex composited views (charts, custom illustrations), `.drawingGroup()`
rasterizes offscreen. Don't overuse — it disables some compositing and increases
memory.

---

## Accessibility-Aware SwiftUI

Every custom view should consume accessibility environment values:

```swift
struct MyMetric: View {
    let value: Double
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    @State private var animatedValue: Double = 0

    var body: some View {
        Text(formatted(animatedValue))
            .onAppear {
                if reduceMotion {
                    animatedValue = value
                } else {
                    withAnimation(.easeOut(duration: 0.4)) {
                        animatedValue = value
                    }
                }
            }
    }
}
```

See `accessibility.md` for the full playbook.

---

## Preview-Driven Design

Every view you ship should have a `#Preview` (or `PreviewProvider`) for:
- Default state
- Empty state
- Error state
- Loading state
- Long content / edge cases
- Dark mode
- XXL Dynamic Type

```swift
#Preview("Default") {
    TransactionRow(.sample)
}

#Preview("Long merchant name") {
    TransactionRow(.sample(merchant: "Very Long Merchant Name That Wraps"))
}

#Preview("Dark mode") {
    TransactionRow(.sample)
        .preferredColorScheme(.dark)
}

#Preview("XXL Type") {
    TransactionRow(.sample)
        .dynamicTypeSize(.accessibility3)
}
```

Design isn't done until all previews look good.

---

## Testing Your Views

- **Snapshot tests** — automate visual regression.
- **UI tests with launch arguments** — use `-uiTestAuthenticated` patterns
  (FynAtlas does this) to bypass auth and test specific flows.
- **Accessibility audits** — Xcode's Accessibility Inspector does heuristic
  checks on a running app.

---

## SwiftUI Anti-Patterns

- **Massive views** with 200+ line bodies.
- **Custom everything** instead of reaching for native `List`, `Form`, `Menu`,
  `Picker`.
- **Hardcoded hex colors** or point sizes scattered through views.
- **Over-use of `GeometryReader`** — prefer modern sizing APIs.
- **`Timer.publish` with heavy state updates** in views — offload to view model.
- **`.onAppear` for data loading** without `.task` — `.task` handles cancellation.
- **Ignoring view identity** — IDs matter for animations and performance.
