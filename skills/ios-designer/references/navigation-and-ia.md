# Navigation & Information Architecture

Navigation is spatial cognition. Users form mental maps of where they've been and
where they can go. The iOS paradigm is proven; don't reinvent it unless you have
a reason that survives scrutiny.

Much of this synthesizes Frank Rausch's essential iOS navigation writing, plus
Apple's HIG and the iOS 26 dynamic-hierarchy updates.

---

## The iOS Navigation Vocabulary

iOS apps compose from a small set of navigation primitives. Master these before
inventing anything.

| Primitive | Use for | SwiftUI API |
|-----------|---------|-------------|
| **Tab Bar** | 3–5 top-level destinations users revisit | `TabView` |
| **Navigation Stack** | Drill-down hierarchy within a tab | `NavigationStack` + `NavigationLink` |
| **Sheet** | Focused task without leaving context | `.sheet` |
| **Full-screen cover** | Long flows that take over (onboarding, auth) | `.fullScreenCover` |
| **Popover** | Contextual info/actions from an anchor | `.popover` |
| **Inspector** (iPadOS) | Persistent side panel | `.inspector` |
| **Split View** (iPadOS/macOS) | Two-column or three-column browsing | `NavigationSplitView` |
| **Alert / Confirmation Dialog** | Critical decisions, destructive actions | `.alert`, `.confirmationDialog` |
| **Menu** | Choose among few options from a button | `Menu` |

---

## Tab Bars

### When to use
- 3–5 distinct top-level areas users return to regularly.
- Destinations are peer-level, not a sequence.
- Users need orientation; the tab bar is the app's home.

### Rules

1. **One tab is always selected.** Never show the tab bar with no selection.
2. **Tab selection never changes programmatically** in response to unrelated
   actions. Users learn "this tab = this destination" and trust it.
3. **Tab items open destinations** — they never trigger sheets, actions, or
   alerts.
4. **Tab bar is visible throughout the app** (except when temporarily covered
   by a presented sheet or full-screen cover).
5. **Labels are nouns**, not verbs. "Activity" not "View Activity".
6. **Icons pair with labels.** Don't rely on icons alone except in highly
   constrained contexts.

### iOS 26 tab bar behavior (Liquid Glass)

On iOS 26, tab bars automatically:
- Apply Liquid Glass material
- Shrink/compress as users scroll down, revealing content
- Expand when users scroll back up
- Morph into different shapes if needed (e.g., search-mode keyboard)

You don't opt in — `TabView` on iOS 26 does this automatically. Don't fight it.

### Example

```swift
TabView {
    DashboardView()
        .tabItem { Label("Home", systemImage: "house.fill") }

    TransactionsView()
        .tabItem { Label("Activity", systemImage: "list.bullet") }

    BudgetsView()
        .tabItem { Label("Budgets", systemImage: "chart.bar.fill") }

    SettingsView()
        .tabItem { Label("Settings", systemImage: "gear") }
}
```

### Anti-patterns
- **More than 5 tabs** — use a "More" tab if you must, but reconsider your IA.
- **A "+" tab that opens a sheet** — put the action in a floating button or
  toolbar.
- **Custom tab bar visuals** — use `TabView`'s native chrome unless you have a
  specific, defensible reason.

---

## Navigation Stack (Drill-down)

### When to use
- Hierarchical content where users go deeper and come back.
- List → detail → sub-detail patterns.

### Rules

1. **Back button shows parent title.** Don't label it "Back" — use the parent
   screen's name.
2. **Swipe-right from left edge** goes back. Don't block this gesture.
3. **Title at the top** identifies current level. Use `.navigationTitle`.
4. **The stack is modeless** — users can always back out.
5. **Disclosure chevrons** (`>`) signal "this row leads deeper".

### Types of titles

- **Large title** (default for top of stack): prominent, friendly. Use when
  branding or orientation matters.
- **Inline title** (smaller, centered): for deep-screens where content takes
  precedence.

```swift
NavigationStack {
    List(transactions) { txn in
        NavigationLink(value: txn) {
            TransactionRow(txn)
        }
    }
    .navigationTitle("Activity")
    .navigationBarTitleDisplayMode(.large)
    .navigationDestination(for: Transaction.self) { txn in
        TransactionDetailView(transaction: txn)
            .navigationBarTitleDisplayMode(.inline)
    }
}
```

### Value-based navigation (iOS 16+)

Prefer `NavigationLink(value:)` over `NavigationLink(destination:)`. It separates
the what-was-tapped from the how-it's-rendered, which enables deep linking, state
restoration, and testability.

```swift
NavigationStack(path: $path) {
    // ... list
}
.navigationDestination(for: Transaction.self) { txn in
    TransactionDetailView(transaction: txn)
}
```

### Anti-patterns
- **Building a stack for a single leaf** — use a sheet instead.
- **Deep stacks (5+)** — users get lost. Flatten the hierarchy.
- **Custom back buttons that silently discard state** — never do this.

---

## Sheets (Low-Friction Modal)

### When to use
- A focused, self-contained task (compose, filter, preview).
- Temporary context that doesn't need a navigation hierarchy.
- Users should be able to dismiss easily.

### Variants

- **Default sheet**: drags from the bottom; takes most of the screen.
- **Form sheet / page sheet** (iPad): smaller, centered.
- **Custom detents** (iOS 16+): control the stop heights.

```swift
.sheet(isPresented: $showFilter) {
    FilterSheet()
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(28)
        .presentationBackground(.regularMaterial)  // or .thinMaterial
}
```

### Rules

1. **Dismissal is easy**: swipe down, tap outside, Done/Close button.
2. **Cancel never discards data silently** in a form — confirm if there's
   unsaved work.
3. **Sheets can stack**, but rarely should. 2 levels deep is the limit.
4. **Present one sheet at a time** per view hierarchy.
5. **Use detents** when the content is shorter than the screen.

### Detent sizing

- `.medium` — half-screen; good for filters, pickers, quick actions.
- `.large` — almost full-screen; good for forms, drill-downs.
- `.custom` — specific point/fraction, for tuned content.

---

## Full-Screen Cover

### When to use
- Onboarding flows
- Sign-in / sign-up
- Camera, document scanner
- Any flow that needs total focus

### Rules
1. Must have a clear **Cancel / Dismiss** path on every screen of the flow.
2. Do **not** use for quick tasks — that's what sheets are for.
3. Preserve state if user cancels mid-flow (where appropriate).

---

## Alerts & Confirmation Dialogs

### When to use
- **Alert**: critical information, single-button acknowledgments, errors that
  block progress.
- **Confirmation Dialog**: ambiguous or destructive actions ("Delete?", "Log out?").

### Rules

1. **Never use alerts for marketing / upsells.** Users learn to dismiss without
   reading.
2. **Destructive actions (delete, logout)** need confirmation with a red
   destructive button.
3. **Confirm Cancel when data is at risk.** "Are you sure you want to discard
   your draft?"
4. **Single-button alerts are usually wrong.** Use inline text or a non-modal
   notification.

### Example

```swift
.alert("Delete this transaction?", isPresented: $showDeleteConfirm) {
    Button("Delete", role: .destructive) { delete() }
    Button("Cancel", role: .cancel) { }
} message: {
    Text("This can't be undone.")
}
```

---

## Inspector (iPadOS / Mac)

A persistent side panel for detail / metadata / context. Great for editor apps,
dashboards, and master-detail flows on larger screens.

```swift
.inspector(isPresented: $showInspector) {
    DetailInspectorView(item: selectedItem)
}
```

### When to use
- iPad landscape / Mac contexts where width permits.
- Users toggle detail visibility without losing their main view.

### When NOT to use
- iPhone — use sheets instead.

---

## Split Views (iPad / Mac)

For master-detail patterns:

```swift
NavigationSplitView {
    List(categories) { cat in
        NavigationLink(value: cat) { Text(cat.name) }
    }
} detail: {
    if let selected {
        CategoryDetailView(category: selected)
    } else {
        EmptyDetailView()
    }
}
```

Three-column version: `NavigationSplitView { } content: { } detail: { }`.

---

## Information Architecture Patterns

### Progressive disclosure
Show the essentials, reveal complexity on demand. Users can always drill into
details, but aren't overwhelmed by them.

- **List row shows**: name + primary fact
- **Row expanded shows**: secondary facts
- **Detail screen shows**: full record

### The 3-tap rule
Any major destination should be reachable in **3 taps** from app launch. If
something takes more, IA needs work.

### Entry vs ambient info
- **Entry points** (tab items, nav links, sheet triggers) are actions.
- **Ambient info** (totals, statuses, badges) are passive. Don't make them
  tappable unless the tap maps to a clear destination.

### Tab-bar + floating-action-button combo
When primary creation action (e.g., "Add transaction") doesn't belong as a tab:
- Use a FAB — floating action button bottom-right.
- Keep the tab bar for navigation; the FAB for creation.
- This is a widely used pattern in finance, task, and note apps.

---

## Example IA: FynAtlas Finance App

A coherent IA for a personal finance app:

```
Root (Tab Bar)
├── Home (Dashboard)
│   ├── Net-position chart
│   ├── This month summary
│   ├── Category spending top 5 (each → Category Detail)
│   ├── Recent activity (3 items) (→ Activity)
│   └── Budget progress
├── Activity
│   ├── Transaction list with filters
│   └── Transaction → Detail → Edit sheet
├── Budgets
│   ├── Budget cards per category
│   └── Budget → Detail → Adjust sheet
└── Settings
    ├── Profile
    ├── Accounts linked
    ├── AI Coach preferences
    └── Data export/import

Floating:
- Add Transaction (FAB) → Manual entry sheet or camera capture
```

This structure:
- Puts the user's primary question ("how am I doing?") on Home.
- Separates browsing (Activity) from management (Budgets).
- Keeps Settings out of the top 3 but accessible.
- Uses a FAB for the primary creation action, not a tab.

---

## Anti-Patterns

- **Hamburger menus** on iOS: violate deference, hide key destinations. Use tabs.
- **Custom navigation bars** that break swipe-back gestures.
- **More than 4 sheet levels** stacked: users lose context.
- **Alerts that aren't actionable** (information-only): use a banner or toast.
- **Changing tabs programmatically** to show a user their notification: use a
  sheet or navigate within the current tab instead.
- **Disclosure chevrons on rows that don't drill down**: misleading affordance.
- **Back buttons that do more than pop**: save-or-discard on tap? Use a confirm.

---

## Navigation Review Checklist

- [ ] Every destination is reachable in ≤ 3 taps
- [ ] Tab count ≤ 5
- [ ] Back always pops the stack; swipe-right-from-edge works
- [ ] Sheets have a visible dismissal path
- [ ] Destructive actions confirm before executing
- [ ] No single-button alerts
- [ ] Nav titles use parent names for back buttons
- [ ] Tab selection never changes programmatically
