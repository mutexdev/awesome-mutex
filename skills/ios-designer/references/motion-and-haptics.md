# Motion & Haptics

Motion and haptics are how an interface *feels*. Done well, users don't notice;
they just trust the app. Done poorly, users feel nauseated, interrupted, or
manipulated.

**Cardinal rule**: Every animation and haptic should have a reason. "It looks
nice" and "it feels fun" are not reasons.

---

## Motion Principles

### 1. Motion serves comprehension
- Transitions show where things come from and go to, preserving spatial memory.
- State changes feel caused (I tapped → it moved), not magic.
- Loading states communicate progress, not just "we're thinking".

### 2. User-initiated → fast & responsive
A button press that takes 300ms to confirm feels broken. User-triggered motion
should be perceptually instant (< 150ms) or springy (feels like a physical
response).

### 3. System-initiated → smooth & deliberate
A screen loading, a notification arriving, or a sync completing should animate
smoothly enough to be noticed but not distract. Lean into linear or ease-out
curves here.

### 4. Directional consistency
- Pushing deeper into a navigation stack → slide in from right.
- Backing out → slide to right.
- Presenting a sheet → slide up from bottom.
- Dismissing a sheet → slide down to bottom.
- Never contradict these. Users learn spatial maps.

### 5. Less is more
If a screen has 5 animations on appear, cut 4. Users see your interface hundreds
of times; motion that thrills on the 1st view exhausts on the 50th.

---

## SwiftUI Animation Curves

### Springs (for user-driven motion)

```swift
// Signature
spring(response: Double, dampingFraction: Double, blendDuration: Double)
```

**Response** controls speed — how quickly motion starts and settles:
- `0.3` — quick, snappy (taps, toggles)
- `0.5` — default feel (most interactions)
- `0.7–0.9` — slower, heavier (large modal presentations)

**Damping fraction** controls bounce:
- `0.5` — bouncy (playful, drawing attention)
- `0.72` — balanced (natural, the sweet spot)
- `0.85` — subtle bounce
- `0.95–1.0` — no bounce, slides to rest

Common presets:
```swift
.animation(.spring(), value: x)                      // System default
.animation(.spring(response: 0.4, dampingFraction: 0.72), value: x)  // Nice default
.animation(.snappy, value: x)                        // Newer shorthand
.animation(.bouncy, value: x)                        // With bounce
.animation(.smooth, value: x)                        // No bounce
```

### Ease curves (for system-initiated motion)

```swift
.animation(.easeInOut(duration: 0.25), value: x)     // Default for most UI
.animation(.easeOut(duration: 0.3), value: x)        // For things appearing
.animation(.easeIn(duration: 0.2), value: x)         // For things disappearing
.animation(.linear(duration: 1.0), value: progress)  // For progress bars, timers
```

### When to use which

| Scenario | Use | Why |
|---------|-----|-----|
| Button press feedback | `.spring(response: 0.3, dampingFraction: 0.7)` | User caused it; feels responsive |
| Sheet/modal presentation | `.spring(response: 0.5, dampingFraction: 0.85)` | Natural physicality |
| Drag + drop release | `.spring(response: 0.4, dampingFraction: 0.65)` | Slight bounce settles in place |
| List row entrance | `.easeOut(duration: 0.35)` with stagger | System-initiated, polite |
| Loading spinner | `.linear(duration: 1.0).repeatForever` | Constant, predictable |
| Progress bar fill | `.easeOut(duration: 0.4)` | Smooth arrival at value |
| Pull-to-refresh settle | `.spring(response: 0.45, dampingFraction: 0.75)` | User-initiated |
| Tab switch | System-default (no explicit animation) | Let SwiftUI handle it |
| Text number change | `.contentTransition(.numericText())` | Apple's digit-tumble |
| Symbol state change | `.symbolEffect(.bounce, value:)` | Curated for symbols |

### Common mistakes

**❌ Springs on loading indicators**
```swift
// WRONG
ProgressView()
    .animation(.spring(), value: progress)  // Bouncing progress is jarring
```

**✅ Linear or ease-out on progress**
```swift
ProgressView(value: progress)
    .animation(.easeOut(duration: 0.4), value: progress)
```

**❌ Animation on every view appear**
```swift
// WRONG — animates on first render, wastes attention
.onAppear {
    withAnimation { scale = 1.0 }
}
```

**✅ Use `.transition()` or initial-state modifiers**
```swift
.scaleEffect(appeared ? 1.0 : 0.9)
.opacity(appeared ? 1.0 : 0.0)
.task { withAnimation(.easeOut(duration: 0.3)) { appeared = true } }
```

**❌ Too many animations at once**
```swift
// WRONG — 3 competing animations
Text("...")
    .animation(.spring(), value: appear)
    .animation(.easeInOut(duration: 0.5), value: highlight)
    .animation(.linear(duration: 1), value: pulse)
```

Limit to 1-2 animations per element. If you need more, consolidate into a single
`withAnimation` block.

---

## Reduce Motion

This is a WCAG requirement and an iOS-expected accessibility accommodation.
~5% of users have vestibular disorders that make moving UIs nauseating.

### Reading the setting

```swift
@Environment(\.accessibilityReduceMotion) private var reduceMotion
```

### Applying it correctly

**Option A: conditional animation**
```swift
.onAppear {
    let animation: Animation? = reduceMotion ? nil : .easeOut(duration: 0.35)
    withAnimation(animation) {
        appeared = true
    }
}
```

**Option B: computed property**
```swift
private var entranceAnimation: Animation? {
    reduceMotion ? nil : .spring(response: 0.4, dampingFraction: 0.72)
}
```

**Option C: short-circuit in the `.onAppear`**
```swift
.onAppear {
    guard !reduceMotion else {
        appeared = true
        return
    }
    withAnimation(.easeOut(duration: 0.35)) {
        appeared = true
    }
}
```

### What to disable vs keep

**Disable completely**:
- Decorative entrance animations
- Bouncing elements
- Parallax effects
- Rotating loading spinners (use a static progress indicator + text)
- Screen transition bounces

**Keep (but simplify)**:
- Essential state transitions (show/hide) — fade is fine
- Focus changes (for VoiceOver)
- Content transitions that communicate change (numeric values) — these have
  functional meaning

**Rule of thumb**: If the motion is communicating something, keep it in a
gentler form. If it's decorative, cut it entirely.

### `withAnimation` caveat

`withAnimation()` does NOT automatically respect reduce motion. You have to
check. Write a wrapper:

```swift
extension View {
    func accessibleAnimation<V: Equatable>(_ animation: Animation?, value: V) -> some View {
        self.animation(
            UIAccessibility.isReduceMotionEnabled ? nil : animation,
            value: value
        )
    }
}
```

Or use SwiftUI's environment-aware version in modern code:

```swift
struct MyView: View {
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @State private var visible = false

    var body: some View {
        content
            .opacity(visible ? 1 : 0)
            .onAppear {
                if reduceMotion {
                    visible = true
                } else {
                    withAnimation(.easeOut(duration: 0.3)) {
                        visible = true
                    }
                }
            }
    }
}
```

---

## Transitions

Transitions describe how a view enters or exits the hierarchy.

### Built-in transitions

```swift
.transition(.opacity)                    // Fade
.transition(.scale)                      // Zoom
.transition(.move(edge: .bottom))        // Slide from edge
.transition(.slide)                      // Horizontal slide
.transition(.asymmetric(insertion: .scale, removal: .opacity))
```

### Matched geometry (hero transitions)

When an element should morph from list to detail:

```swift
struct GalleryView: View {
    @Namespace private var hero
    @State private var selected: Photo?

    var body: some View {
        ZStack {
            grid
            if let selected {
                detail(for: selected)
                    .matchedGeometryEffect(id: selected.id, in: hero)
            }
        }
    }
}
```

This is the foundation for iOS's polished "tap thumbnail → full screen" feel.
Used correctly, it creates a spatial anchor the user can follow.

### Custom transitions

Combine with `.combined`:

```swift
.transition(.scale.combined(with: .opacity))
```

---

## Haptics & Sensory Feedback

iOS has a rich haptic vocabulary. Used correctly, it reinforces significant
moments; used wrong, it feels nagging.

### SwiftUI's `.sensoryFeedback`

```swift
// Fires when trigger value changes
Button { count += 1 } label: { Text("Tap") }
    .sensoryFeedback(.increase, trigger: count)
```

### Feedback types

| Type | Meaning | When to use |
|------|---------|-------------|
| `.success` | Positive outcome | Form submitted, payment completed |
| `.warning` | Alert user | Destructive action confirmation |
| `.error` | Failure | Validation failure, network error |
| `.selection` | User changed selection | Picker, segmented control |
| `.impact(.light)` | Subtle bump | Toggle switch, small state change |
| `.impact(.medium)` | Noticeable bump | Button press (use sparingly) |
| `.impact(.heavy)` | Strong impact | Drag-to-delete confirm, major action |
| `.increase` / `.decrease` | Value change | Stepper, slider |
| `.start` / `.stop` | Activity begins/ends | Recording, timer |
| `.alignment` | Element snapped | Drag-snap-to-grid |
| `.levelChange` | Threshold crossed | Progress milestone |

### UIKit alternative

```swift
let generator = UIImpactFeedbackGenerator(style: .medium)
generator.prepare()  // Call this ahead of time for lower latency
generator.impactOccurred()

// For notifications
UINotificationFeedbackGenerator().notificationOccurred(.success)

// For selection
UISelectionFeedbackGenerator().selectionChanged()
```

`.prepare()` pre-warms the Taptic Engine, reducing perceived lag. Call it when
the user approaches an action, then fire on execution.

### Haptic rules

1. **Reinforce, don't replace visual feedback.** Haptic alone is invisible.
2. **Reserve for significance.** Success on payment: yes. Success on typing:
   annoying.
3. **Match intensity to moment.** Delete confirmation needs heavy; picker change
   needs light.
4. **Don't chain haptics.** Two in a row feels jittery.
5. **Respect system settings.** Users can disable haptics system-wide;
   `.sensoryFeedback` honors this automatically.
6. **Test on real devices.** Simulator doesn't produce haptics.

---

## Motion + Haptic Pairings (Worked Examples)

### Toggle switch
```swift
Toggle("Notifications", isOn: $enabled)
    .sensoryFeedback(.selection, trigger: enabled)
    // Motion is built into the toggle
```

### Success after form submit
```swift
Button("Save") { submit() }
    .sensoryFeedback(.success, trigger: savedCount)
    // + show a success toast with scale+opacity transition
```

### Drag to delete
```swift
row
    .offset(x: dragOffset)
    .gesture(
        DragGesture()
            .onChanged { dragOffset = $0.translation.width }
            .onEnded { value in
                if value.translation.width < -100 {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        deleted = true
                    }
                } else {
                    withAnimation(.spring()) {
                        dragOffset = 0
                    }
                }
            }
    )
```

### Button press with scale + haptic
```swift
Button(action: submit) { Text("Submit") }
    .buttonStyle(ScaledButtonStyle())

struct ScaledButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
            .sensoryFeedback(.impact(weight: .light), trigger: configuration.isPressed)
    }
}
```

### Stagger-appearing list
```swift
ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
    RowView(item: item)
        .staggeredAppear(index: index, maxStagger: 6)
}

struct StaggeredAppearModifier: ViewModifier {
    let index: Int
    let maxStagger: Int
    @State private var appeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 12)
            .onAppear {
                guard !reduceMotion else {
                    appeared = true
                    return
                }
                let delay = index < maxStagger ? Double(index) * 0.06 : 0
                withAnimation(.easeOut(duration: 0.35).delay(delay)) {
                    appeared = true
                }
            }
    }
}
```

---

## Motion Review Checklist

Before shipping motion:

- [ ] Every animation has a reason tied to a principle
- [ ] User-initiated motion uses springs; system-initiated uses eases
- [ ] Reduce Motion is handled everywhere
- [ ] No more than 2 simultaneous animations per screen
- [ ] Entrance animations don't replay on every reappearance
- [ ] Haptic feedback only on significant moments
- [ ] Tested on a real device, not just simulator
- [ ] Works with VoiceOver focus (focus changes shouldn't trigger decorative motion)
