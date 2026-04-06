# Case Studies — What Great iOS Apps Teach Us

Great apps are arguments about how to design. Studying them teaches you faster
than any principle doc. This reference distills patterns from apps that have
won Apple Design Awards or established the bar for a category.

**How to use this**: when designing a screen, think about which of these apps
has solved a similar problem. Borrow their patterns; don't copy their pixels.

---

## Things 3 (Cultured Code) — Apple Design Award

**Category**: Task management. **Why it matters**: It redefined what "clean" looks
like on iOS.

### What Things does right

**1. Typography is the UI.**
Most screens have no chrome, no dividers, no backgrounds behind rows. Just
text, arranged in a strong hierarchy: big friendly titles, medium bodies,
small metadata. Colors are rare and meaningful (blue for stars, yellow for
today).

**2. Gestures discovered through use.**
Swipe-right on a task to reschedule. Pull-to-create a task. Tap empty space to
dismiss. These aren't documented in the UI — they're learned, and rewarded
with haptic feedback.

**3. Magic Plus Button.**
The plus button is draggable — drop it where you want the new task to be
inserted. A single button does positioned creation. This is design that
respects power users without confusing novices.

**4. Restraint over richness.**
Things has no themes, no custom colors, no decoration. It's a bet: the content
is rich enough. Your to-do list is the decoration.

### Patterns to steal for FynAtlas

- **Lean on typography for hierarchy** instead of backgrounds and borders.
- **Use color as emphasis**, not as structure.
- **Hide power features behind learnable gestures** (swipe-to-categorize a
  transaction, drag-to-reorder budget categories).

---

## Linear — Best-in-Class Productivity

**Category**: Project management. **Why it matters**: It proved that dense,
data-heavy UIs can still be beautiful.

### What Linear does right

**1. Information density without clutter.**
A single Linear screen shows 20+ items with status, assignees, priority, labels,
and due dates. It doesn't feel overwhelming because:
- Color is used for single bits of state (priority chip, status dot)
- Icons are small and consistent
- Whitespace is tight but breathes
- Every element has a job; nothing is decorative

**2. Keyboard-first design, touch-friendly.**
Linear is designed to be fast. Every command has a shortcut; the command menu
(⌘K) is ever-present. On iOS, this translates to: minimal taps, good search,
muscle memory.

**3. Inline editing.**
Tap a title to edit it in place. Tap a status to change it via popover. No
navigation to detail screens unless you want the full context.

### Patterns to steal for FynAtlas

- **Dense activity lists**: use Linear-style compact rows for transaction lists,
  with icons + color-coded category chips.
- **Inline editing**: let users change a transaction's category without opening
  a detail sheet.
- **Command menu-like search**: a global search that surfaces transactions,
  categories, and insights quickly.

---

## CARROT Weather — Award for Personality

**Category**: Weather. **Why it matters**: It shows how voice and motion create
identity.

### What CARROT does right

**1. A voice.** CARROT talks to you. "Rain. Bring an umbrella, meatbag." It
anthropomorphizes with careful restraint — playful enough to remember, not so
much it becomes tiresome.

**2. Easter eggs as a reward system.** Secret locations, unlockable cosmetics.
Personality is *layered*: defaults work for everyone; discovery rewards
curiosity.

**3. Tactile motion.** Pulling-to-refresh has a specific physical feel.
Transitions are chunky and intentional.

### Patterns to steal

- **Give insights a voice.** A finance app's weekly insight can say "You beat
  your food budget by $40 this week — $20 more than last week" instead of
  "Food: $160 vs. $200 budget".
- **Reward discovery** with details users don't need to know but love to find.

---

## Copilot Money — Modern Finance App

**Category**: Personal finance. **Why it matters**: The current bar for iOS
finance UI. This is the app FynAtlas is competing with.

### What Copilot does right

**1. Categorization confidence.** Copilot auto-categorizes transactions with
ML, shows its confidence, and lets users teach it. The UI makes it clear when
a category was user-set vs. AI-predicted.

**2. Net-worth chart is the anchor.** The dashboard's hero is a single big
chart that scrubs horizontally. You can see exactly where you were on any
given day. It's beautiful and functional.

**3. Spending vs. budget as gauges.** Not just bars — ring charts with color
transitions as you approach limits. The visual tells the story before the
number does.

**4. Onboarding takes time.** Copilot's onboarding is long but deliberate.
They invest in explaining, because if you quit during connect-accounts, you
never come back. Every step has a progress indicator, friendly copy, and a
"Skip for now" option.

### Patterns to steal for FynAtlas

- **Lead with one hero chart** on the dashboard — the thing the user checks
  every day.
- **Make AI actions feel like collaboration**: show confidence, let users
  correct, learn from corrections.
- **Ring gauges for budget progress**, not just bars.
- **Invest in onboarding** — it's where trust is earned or lost.

---

## Play (Apple Design Award 2023, Visuals & Graphics)

**Category**: Prototyping app. **Why it matters**: It shows how SwiftUI-native
design can feel premium.

### What Play does right

**1. Controls feel like real objects.** Sliders have subtle shadows, color
pickers have heft, drag handles have mass. Play never feels flat.

**2. Inspectors replace modals.** A persistent sidebar shows properties of the
selected element, updating live. No modals interrupting the flow.

**3. Motion as signature.** Opening/closing panels, switching tools, dropping
an element — all have specific, consistent animation. The app has a "feel".

### Patterns to steal

- **Treat controls as objects.** Small physicality cues (pressed state,
  elevation change) make interfaces feel trustworthy.
- **Signature motion.** A couple of characteristic animations that appear
  throughout can become part of brand.

---

## CapWords (Apple Design Award 2025, Delight & Fun)

**Category**: Vocabulary learning. **Why it matters**: It shows how delight is
engineered, not sprinkled.

### What CapWords does right

**1. Delight is earned, not demanded.** The celebration comes after the user
does the work, reinforcing effort. Small confetti, a satisfying sound, then
back to work.

**2. SF Symbols animations do 80% of the visual flair.** No custom Lottie files
— just `.symbolEffect(.bounce)` at the right moments.

**3. Pace is varied.** Fast quizzes, slow reading, bouncy celebrations, calm
review. The app knows when to be energetic and when to be quiet.

### Patterns to steal

- **Celebrate completion, not engagement.** Confetti after "paid off a credit
  card", not after "opened the app".
- **Use SF Symbols animations generously.** They're free and they're on-brand
  for iOS.
- **Vary pace across screens.** A dashboard can be calm; a review flow can be
  energetic.

---

## Speechify (Apple Design Award 2025, Inclusivity)

**Category**: Text-to-speech. **Why it matters**: It demonstrates
accessibility-first design as competitive advantage.

### What Speechify does right

**1. VoiceOver isn't retrofitted.** Every screen is navigable, every control
labeled. Because the app is about audio, they can't phone it in.

**2. Dynamic Type scales gracefully.** Text grows, layouts reflow, nothing
truncates.

**3. High contrast mode is tested.** The app looks good with increased
contrast — not as an afterthought, as an equally considered mode.

### Patterns to steal

- **Design for Dynamic Type XXL first.** If it works at the largest size,
  everything smaller is easy.
- **Audit every screen with VoiceOver.** Not as a QA step — as a design step.
- **Treat accessibility modes as legitimate design states**, not edge cases.

---

## Ivory (Tapbots) — Mastodon Client

**Category**: Social. **Why it matters**: It shows how to port a visual identity
across iOS versions gracefully.

### What Ivory does right

**1. Consistent visual language across OS changes.** Ivory's tab bar, sheets,
and typography read as unmistakably Tapbots — but they adopt system patterns
(Liquid Glass in 26) fluidly.

**2. Thoughtful defaults, power customization.** Defaults are great. But if
you want to change the bottom bar, tweak gestures, or adjust timeline density
— you can, deeply. Preferences are organized, not a dumping ground.

**3. Gestures for navigation.** Swipe between columns, long-press for
context. Power users fly.

### Patterns to steal

- **Adopt new iOS idioms** without losing your identity.
- **Preferences reveal power without bloating the main UI.**

---

## Soor — Apple Music Alternative (Honorable Mention)

**Category**: Music. **Why it matters**: It demonstrates album-art-forward
design.

### What Soor does right

- Album art drives the color palette of each screen via dynamic extraction.
- Now-playing is a full-screen moment with fluid transitions.
- Custom cover flow with physics.

### Patterns to steal

- **Content-derived color palettes** — a budget detail screen could tint itself
  based on the category color.

---

## Drawing Patterns Together

From these case studies, recurring patterns:

| Pattern | Examples |
|---------|----------|
| **Typography carries hierarchy** | Things, Ivory, Linear |
| **One hero element per screen** | Copilot (chart), Things (title) |
| **Gesture-rich, discoverable** | Things, Ivory, Linear |
| **Delight tied to accomplishment** | CapWords, Things |
| **SF Symbols animations for flair** | CapWords, Play |
| **Accessibility-first** | Speechify, Things |
| **Content color drives screen** | Soor |
| **Signature motion** | Play, CARROT |
| **AI as collaboration** | Copilot |
| **Onboarding as trust-building** | Copilot, Play |

---

## Using Case Studies in Design

When you're stuck on a screen:
1. **Identify the problem type** (dense list? hero chart? settings? onboarding?)
2. **Recall apps that solved this problem well** (Linear for lists, Copilot for
   charts, Things for settings clarity, Play for onboarding)
3. **Study their pattern** — not their pixels. What principle are they
   applying?
4. **Apply the principle** with FynAtlas's tokens and voice.

The goal is never to clone. It's to absorb patterns from the best apps and
apply them fluently to your context.

---

## Recommended Further Study

Apps worth installing and disassembling with attention:
- **Things 3, Fantastical, Bear** — consumer productivity
- **Copilot, Monarch, Lunch Money** — finance
- **Linear, Things, Raycast** — productivity power tools
- **Ivory, Mona, Mastoot** — Mastodon clients (varied takes on same content)
- **Calm, Headspace** — calm aesthetic
- **Play, Figma, Sketch** — design tools
- **Arc, Cron, Amie** — modern cross-platform tools
- **Apple's first-party apps** — Notes, Reminders, Weather, Health

Spend 20 minutes per app, not browsing but **noticing**. Read every screen.
Count the tokens (how many fonts? how many colors? how many corner radii?).
Watch the transitions. Listen to the haptics.

This is how you develop taste.
