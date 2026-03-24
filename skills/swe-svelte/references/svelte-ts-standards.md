# Svelte 5 + TypeScript Coding Standards — Complete Reference

Read specific sections as needed — you don't need to load this entire file for every task.

## Table of Contents

1. [TypeScript Configuration](#typescript-configuration)
2. [TypeScript Idioms](#typescript-idioms)
3. [Svelte 5 Runes — Complete Guide](#svelte-5-runes--complete-guide)
4. [Component Patterns](#component-patterns)
5. [SvelteKit Data Loading](#sveltekit-data-loading)
6. [Form Actions](#form-actions)
7. [State Management](#state-management)
8. [Accessibility Checklist](#accessibility-checklist)
9. [Performance Guidelines](#performance-guidelines)
10. [Testing Recipes](#testing-recipes)
11. [Security Checklist](#security-checklist)
12. [Greenfield Project Bootstrap](#greenfield-project-bootstrap)

---

## TypeScript Configuration

### Recommended `tsconfig.json`

```json
{
  "extends": "./.svelte-kit/tsconfig.json",
  "compilerOptions": {
    "strict": true,
    "verbatimModuleSyntax": true,
    "isolatedModules": true,
    "moduleResolution": "bundler",
    "target": "ES2022",
    "module": "ESNext"
  }
}
```

**Why these settings matter:**
- `strict: true` — enables `strictNullChecks`, `noImplicitAny`, and more; catches entire classes of runtime bugs at compile time
- `verbatimModuleSyntax: true` — forces explicit `import type` so the bundler knows what to tree-shake
- `isolatedModules: true` — ensures each file is type-checkable in isolation (required by Vite)
- `moduleResolution: "bundler"` — aligns with how Vite actually resolves modules

### Ambient Type Declarations (`src/app.d.ts`)

Use this file for project-wide type augmentations:

```typescript
// src/app.d.ts
declare global {
  namespace App {
    interface Locals {
      user: { id: string; email: string } | null
    }
    interface PageData {
      // shared data available on all pages via $page.data
    }
    interface Error {
      message: string
      code?: string
    }
  }
}

export {}
```

---

## TypeScript Idioms

### Never Use `any`

```typescript
// ❌ Bad — disables all type checking
function process(data: any) { ... }

// ✅ Good — forces you to narrow the type before using it
function process(data: unknown) {
  if (typeof data === 'string') { ... }
}

// ✅ Also good — use a proper type
function process(data: UserResponse) { ... }
```

### Use `satisfies` to Validate Literals

```typescript
// satisfies checks the type without widening it
const config = {
  theme: 'dark',
  locale: 'en-US',
  features: { analytics: true }
} satisfies AppConfig

// config.theme is still inferred as 'dark', not string
```

### Discriminated Unions for State

Model async states explicitly — never scatter `isLoading`, `isError`, `data` as three separate booleans:

```typescript
type AsyncState<T> =
  | { status: 'idle' }
  | { status: 'loading' }
  | { status: 'success'; data: T }
  | { status: 'error'; error: Error }

// In a component:
let state = $state<AsyncState<User>>({ status: 'idle' })

// Narrow cleanly
if (state.status === 'success') {
  console.log(state.data.email) // ✅ TypeScript knows data exists
}
```

### Prefer `interface` for Objects, `type` for Unions

```typescript
// Interface — for objects and shapes (can be extended/merged)
interface User {
  id: string
  name: string
  email: string
}

// Type — for unions, intersections, and computed types
type Status = 'idle' | 'loading' | 'success' | 'error'
type AdminUser = User & { role: 'admin' }
type UserKeys = keyof User
```

### Explicit Return Types on Functions

TypeScript can infer return types, but explicit annotations prevent accidental type widening and make refactoring safer:

```typescript
// ❌ Can accidentally return undefined in some branches
function getUser(id: string) {
  if (cache.has(id)) return cache.get(id)
  // forgets to handle the else case
}

// ✅ Compiler forces you to handle all paths
function getUser(id: string): User | null {
  return cache.get(id) ?? null
}
```

### Utility Types

Use built-in utility types rather than duplicating structures:

```typescript
type UserPreview = Pick<User, 'id' | 'name'>
type PartialUser = Partial<User>
type RequiredConfig = Required<AppConfig>
type ReadonlyUser = Readonly<User>
type UserRecord = Record<string, User>
```

---

## Svelte 5 Runes — Complete Guide

### `$state()` — Reactive State

```svelte
<script lang="ts">
  // Primitive state
  let count = $state(0)
  let name = $state('')

  // Object state — deep reactivity (Svelte proxies the object)
  let user = $state({ name: 'Alice', age: 30 })
  user.age++ // ✅ reactive, no need to reassign

  // Typed state
  let items = $state<string[]>([])
</script>
```

**`$state.raw()`** — use for large datasets or values from external libraries where deep proxying is unnecessary or harmful:

```svelte
<script lang="ts">
  // Only reassignment triggers reactivity, not mutation
  let dataset = $state.raw<DataPoint[]>([])

  function updateDataset(newData: DataPoint[]) {
    dataset = newData // ✅ triggers update
    // dataset.push(...) would NOT trigger update
  }
</script>
```

**`$state` in `.svelte.ts` files** — share reactive state across components without full stores:

```typescript
// src/lib/cart.svelte.ts
export class CartStore {
  items = $state<CartItem[]>([])

  get total() {
    return $derived(this.items.reduce((sum, item) => sum + item.price, 0))
  }

  addItem(item: CartItem) {
    this.items.push(item)
  }
}

export const cart = new CartStore()
```

### `$derived()` — Computed Values

Use `$derived` when you want a value that automatically recalculates when its dependencies change. It is memoized — it only recalculates when needed.

```svelte
<script lang="ts">
  let count = $state(0)

  // Simple expression
  let doubled = $derived(count * 2)

  // Complex computation — use $derived.by
  let filtered = $derived.by(() => {
    return items.filter(item => item.active).sort((a, b) => a.name.localeCompare(b.name))
  })
</script>
```

**The golden rule**: if you find yourself writing `$effect` to update a variable when something changes, you almost certainly want `$derived` instead:

```svelte
<script lang="ts">
  let items = $state<string[]>([])

  // ❌ Wrong — using $effect to derive a value
  let count = $state(0)
  $effect(() => { count = items.length }) // unnecessary

  // ✅ Right — $derived knows when to update automatically
  let count = $derived(items.length)
</script>
```

### `$effect()` — Side Effects

Use `$effect` for things that need to happen *as a consequence* of state changes, especially DOM interactions or external subscriptions:

```svelte
<script lang="ts">
  let searchQuery = $state('')

  // Analytics — fire when query changes
  $effect(() => {
    if (searchQuery.length > 2) {
      analytics.track('search', { query: searchQuery })
    }
  })

  // External subscription — always clean up
  $effect(() => {
    const unsubscribe = externalEventBus.on('update', handler)
    return () => unsubscribe() // cleanup runs before next effect or on unmount
  })

  // DOM manipulation — after Svelte updates the DOM
  $effect(() => {
    canvas.width = containerWidth
    canvas.height = containerHeight
    redraw()
  })
</script>
```

**Things that are NOT good uses of `$effect`:**
- Computing a value from state (use `$derived`)
- Updating one piece of state based on another (restructure your state model instead)
- Calling `fetch` to initialize data (use a SvelteKit load function instead)

### `$props()` — Component Props

```svelte
<script lang="ts">
  // Define props with an interface for clarity
  interface Props {
    name: string
    age?: number              // optional with default
    onSelect?: (id: string) => void  // optional callback
    children?: Snippet        // slot-like content
  }

  let { name, age = 25, onSelect, children }: Props = $props()
</script>
```

**`$bindable()` — two-way binding:**

```svelte
<script lang="ts">
  interface Props {
    value: string
  }

  let { value = $bindable() }: Props = $props()
</script>

<input bind:value />
```

**Note:** only use `$bindable()` deliberately. Prefer one-way data flow (props down, callbacks up) unless two-way binding genuinely simplifies things.

### `$inspect()` — Debug Reactive Values

```svelte
<script lang="ts">
  let count = $state(0)
  $inspect(count) // logs to console whenever count changes; strip before shipping
</script>
```

---

## Component Patterns

### Snippet Pattern (Svelte 5 replacement for slots)

```svelte
<!-- Card.svelte -->
<script lang="ts">
  import type { Snippet } from 'svelte'

  interface Props {
    title: string
    children: Snippet
    actions?: Snippet
  }

  let { title, children, actions }: Props = $props()
</script>

<div class="card">
  <h2>{title}</h2>
  <div class="body">{@render children()}</div>
  {#if actions}
    <div class="actions">{@render actions()}</div>
  {/if}
</div>
```

```svelte
<!-- Usage -->
<Card title="Hello">
  <p>Body content goes here</p>

  {#snippet actions()}
    <button>Save</button>
    <button>Cancel</button>
  {/snippet}
</Card>
```

### Event Handling Pattern

In Svelte 5, pass event handlers as props (not `on:event` directives):

```svelte
<!-- Button.svelte -->
<script lang="ts">
  interface Props {
    label: string
    onclick?: (event: MouseEvent) => void
    disabled?: boolean
  }

  let { label, onclick, disabled = false }: Props = $props()
</script>

<button {onclick} {disabled}>{label}</button>
```

### Loading / Error / Empty States

Always handle all three states in components that fetch or receive async data:

```svelte
<script lang="ts">
  interface Props {
    items: string[] | null
    loading: boolean
    error: string | null
  }

  let { items, loading, error }: Props = $props()
</script>

{#if loading}
  <div role="status" aria-busy="true">Loading…</div>
{:else if error}
  <div role="alert">{error}</div>
{:else if items && items.length === 0}
  <p>No items found.</p>
{:else if items}
  <ul>
    {#each items as item (item)}
      <li>{item}</li>
    {/each}
  </ul>
{/if}
```

Note the `(item)` key in `{#each}` — always provide a key to help Svelte update the DOM efficiently.

### Reactive Class Pattern (.svelte.ts)

For shared reactive logic that belongs to multiple components:

```typescript
// src/lib/pagination.svelte.ts
export class Pagination {
  page = $state(1)
  pageSize = $state(10)
  total = $state(0)

  pageCount = $derived(Math.ceil(this.total / this.pageSize))
  hasNext = $derived(this.page < this.pageCount)
  hasPrev = $derived(this.page > 1)

  next() { if (this.hasNext) this.page++ }
  prev() { if (this.hasPrev) this.page-- }
}
```

---

## SvelteKit Data Loading

### Load Function Pattern

```typescript
// src/routes/users/+page.server.ts
import type { PageServerLoad } from './$types'
import { error } from '@sveltejs/kit'

export const load: PageServerLoad = async ({ fetch, locals, params }) => {
  // locals.user set by a hook
  if (!locals.user) {
    error(401, 'Unauthorized')
  }

  const res = await fetch(`/api/users/${params.id}`)
  if (!res.ok) {
    error(res.status, 'Failed to load user')
  }

  const user = await res.json() as User
  return { user } // typed — PageData inferred from this return type
}
```

```svelte
<!-- src/routes/users/+page.svelte -->
<script lang="ts">
  import type { PageData } from './$types'

  let { data }: { data: PageData } = $props()
  // data.user is fully typed
</script>

<h1>{data.user.name}</h1>
```

### Streaming / Deferred Data

For expensive data that shouldn't block the whole page:

```typescript
// +page.server.ts
export const load: PageServerLoad = async ({ fetch }) => {
  return {
    // This resolves immediately
    title: 'Dashboard',
    // This is a promise — SvelteKit streams it
    analytics: fetch('/api/analytics').then(r => r.json()),
  }
}
```

```svelte
{#await data.analytics}
  <Spinner />
{:then analytics}
  <Chart {analytics} />
{:catch error}
  <p>Could not load analytics.</p>
{/await}
```

---

## Form Actions

Prefer form actions over raw `fetch` for mutations. They work without JavaScript and get enhanced by `use:enhance`.

```typescript
// src/routes/profile/+page.server.ts
import { fail, redirect } from '@sveltejs/kit'
import type { Actions } from './$types'

export const actions: Actions = {
  updateProfile: async ({ request, locals }) => {
    const data = await request.formData()
    const name = data.get('name')

    if (typeof name !== 'string' || name.length < 2) {
      return fail(400, { name, error: 'Name must be at least 2 characters' })
    }

    await db.user.update({ where: { id: locals.user.id }, data: { name } })
    return { success: true }
  }
}
```

```svelte
<!-- src/routes/profile/+page.svelte -->
<script lang="ts">
  import { enhance } from '$app/forms'
  import type { ActionData, PageData } from './$types'

  let { data, form }: { data: PageData; form: ActionData } = $props()
</script>

<form method="POST" action="?/updateProfile" use:enhance>
  <input name="name" value={data.user.name} />
  {#if form?.error}
    <p role="alert">{form.error}</p>
  {/if}
  <button type="submit">Save</button>
</form>
```

---

## State Management

### Decision Guide

| Scope | Solution |
|-------|----------|
| Within a component | `$state()` in the component |
| Parent ↔ child | Props down + callback props up |
| Sibling components (simple) | Lift state to common parent |
| Shared across routes (complex) | `.svelte.ts` class with `$state` |
| Server state (auth, session) | SvelteKit `locals` + `+layout.server.ts` |
| URL-driven state (filters, pagination) | URL search params via `$page.url.searchParams` |

**Avoid Svelte stores** for most cases in Svelte 5 — the `.svelte.ts` class pattern with `$state` is more ergonomic and fully typed.

### When Stores Are Still Useful

- Integration with third-party libraries that expect a store interface
- Writable state you need to subscribe to outside of `.svelte` files

---

## Accessibility Checklist

Apply to every component with interactive elements:

- [ ] Use semantic HTML first (`<button>`, `<a>`, `<nav>`, `<main>`, `<header>`)
- [ ] Every image has meaningful `alt` text (or `alt=""` if decorative)
- [ ] Form inputs are associated with `<label>` elements via `for`/`id`
- [ ] Error messages are associated with their input via `aria-describedby`
- [ ] Interactive elements are keyboard-navigable (focus styles are visible)
- [ ] Modal / dialog traps focus and is dismissible with Escape
- [ ] Color alone is not the only way information is conveyed
- [ ] Dynamic content updates are announced via `aria-live` regions
- [ ] `role="alert"` for urgent messages; `role="status"` for non-urgent
- [ ] Loading states use `aria-busy="true"` on the relevant container
- [ ] Tab order follows visual order in the document

---

## Performance Guidelines

### Minimize Reactive Surface Area

Reactive state triggers re-evaluation of everything that reads it. Keep state small and localized:

```typescript
// ❌ One big reactive blob — everything re-renders when anything changes
let appState = $state({ user, cart, theme, notifications, ... })

// ✅ Separate concerns — only what reads cart re-renders when cart changes
let cart = $state<CartItem[]>([])
let user = $state<User | null>(null)
```

### Keyed Each Blocks

Always provide a unique key in `{#each}` to avoid unnecessary DOM recreation:

```svelte
<!-- ❌ No key — Svelte may recreate DOM nodes unnecessarily -->
{#each items as item}

<!-- ✅ Keyed — Svelte updates the existing node -->
{#each items as item (item.id)}
```

### Lazy Loading Routes and Components

SvelteKit code-splits routes automatically. For heavy components within a route:

```svelte
<script lang="ts">
  import { onMount } from 'svelte'
  let HeavyChart: typeof import('$lib/HeavyChart.svelte').default | undefined

  onMount(async () => {
    HeavyChart = (await import('$lib/HeavyChart.svelte')).default
  })
</script>

{#if HeavyChart}
  <svelte:component this={HeavyChart} />
{:else}
  <Skeleton />
{/if}
```

### Avoid Unnecessary Subscriptions in `$effect`

```typescript
// ❌ Effect runs on every render cycle with no cleanup
$effect(() => {
  document.title = `${count} items`
})

// ✅ Same, but this is actually fine — $effect tracks dependencies,
// so it only runs when count changes. But do add cleanup if you
// set up anything that needs to be torn down.
```

### Image Optimization

In SvelteKit projects, use `@sveltejs/enhanced-img` for automatic optimization:

```svelte
<enhanced:img src="./hero.jpg" alt="Hero image" />
```

---

## Testing Recipes

### Component Unit Test (Vitest + @testing-library/svelte)

```typescript
// src/lib/components/Counter.test.ts
import { render, screen, fireEvent } from '@testing-library/svelte'
import { expect, test } from 'vitest'
import Counter from './Counter.svelte'

test('starts at initial count', () => {
  render(Counter, { initialCount: 5 })
  expect(screen.getByText('5')).toBeInTheDocument()
})

test('increments when button clicked', async () => {
  render(Counter, { initialCount: 0 })
  await fireEvent.click(screen.getByRole('button', { name: /increment/i }))
  expect(screen.getByText('1')).toBeInTheDocument()
})

test('calls onchange when count changes', async () => {
  const onchange = vi.fn()
  render(Counter, { initialCount: 0, onchange })
  await fireEvent.click(screen.getByRole('button', { name: /increment/i }))
  expect(onchange).toHaveBeenCalledWith(1)
})
```

### Testing a Store / Reactive Class

```typescript
// src/lib/cart.svelte.test.ts
import { CartStore } from './cart.svelte'
import { expect, test } from 'vitest'

test('starts empty', () => {
  const cart = new CartStore()
  expect(cart.items).toEqual([])
  expect(cart.total).toBe(0)
})

test('adds items and updates total', () => {
  const cart = new CartStore()
  cart.addItem({ id: '1', name: 'Widget', price: 9.99 })
  expect(cart.items).toHaveLength(1)
  expect(cart.total).toBeCloseTo(9.99)
})
```

### Mocking `fetch` in Load Functions

```typescript
// src/routes/users/+page.server.test.ts
import { load } from './+page.server'
import { expect, test, vi } from 'vitest'

test('returns user data', async () => {
  const mockFetch = vi.fn().mockResolvedValue({
    ok: true,
    json: async () => ({ id: '1', name: 'Alice' }),
  })

  const result = await load({
    fetch: mockFetch as any,
    locals: { user: { id: '1', email: 'alice@example.com' } },
    params: { id: '1' },
  } as any)

  expect(result.user.name).toBe('Alice')
})
```

### Playwright E2E Test

```typescript
// tests/profile.test.ts
import { test, expect } from '@playwright/test'

test('user can update their profile name', async ({ page }) => {
  await page.goto('/profile')
  await page.fill('input[name="name"]', 'New Name')
  await page.click('button[type="submit"]')
  await expect(page.locator('[data-testid="success-message"]')).toBeVisible()
})
```

---

## Security Checklist

Apply to every SvelteKit route that handles user input or sensitive data:

- [ ] Validate all form data server-side — never trust client input
- [ ] Use `locals.user` for auth checks in load functions and actions
- [ ] Never expose secrets via `+page.server.ts` return values (they go to the client)
- [ ] Sanitize HTML before rendering with `{@html ...}` (or avoid `{@html}` entirely)
- [ ] Set `Content-Security-Policy` headers in `hooks.server.ts`
- [ ] Use `HttpOnly`, `Secure`, `SameSite=Strict` for session cookies
- [ ] Rate-limit API routes in `+server.ts`
- [ ] Validate and type-check file uploads (MIME type + size)
- [ ] Never log passwords, tokens, or PII
- [ ] Use CSRF protection (SvelteKit form actions handle this automatically via `use:enhance`)

---

## Greenfield Project Bootstrap

When starting a brand-new SvelteKit + TypeScript project, use this checklist to set it up correctly from day one.

### 1. Create the project

```bash
npx sv create my-app
# Choose: SvelteKit minimal (or skeleton)
# Choose: TypeScript
# Add: ESLint, Prettier, Vitest, Playwright
cd my-app && npm install
```

### 2. Verify `tsconfig.json` — add any missing options

```json
{
  "extends": "./.svelte-kit/tsconfig.json",
  "compilerOptions": {
    "strict": true,
    "verbatimModuleSyntax": true
  }
}
```

### 3. Set up `src/app.d.ts` from the start

```typescript
declare global {
  namespace App {
    interface Locals {
      user: { id: string; email: string } | null
    }
    interface Error {
      message: string
      code?: string
    }
  }
}
export {}
```

### 4. Create a `$lib` structure immediately

```
src/lib/
├── components/     # Reusable UI components
├── server/         # Server-only helpers (never imported in .svelte)
├── types/          # Shared interfaces and types
└── utils/          # Pure utility functions (no side effects)
```

### 5. Configure ESLint for Svelte 5

Install and configure `eslint-plugin-svelte` with the Svelte 5 flat config:

```js
// eslint.config.js
import svelte from 'eslint-plugin-svelte'
import tseslint from 'typescript-eslint'

export default tseslint.config(
  ...svelte.configs['flat/recommended'],
  {
    rules: {
      'svelte/no-unused-svelte-ignore': 'error',
      '@typescript-eslint/no-explicit-any': 'error',
    }
  }
)
```

### 6. Add a root `+layout.server.ts` for auth

This is the natural place to check session state on every route:

```typescript
// src/routes/+layout.server.ts
import type { LayoutServerLoad } from './$types'

export const load: LayoutServerLoad = async ({ locals }) => {
  return {
    user: locals.user ?? null
  }
}
```

### Common Third-Party Library Choices

| Need | Recommended library |
|------|-------------------|
| Form validation | `zod` (works both server and client) |
| Date formatting | `date-fns` (tree-shakeable) |
| Icons | `lucide-svelte` or `@iconify/svelte` |
| UI components | `shadcn-svelte` (Tailwind-based, copy/paste) |
| Charts | `layerchart` (Svelte 5 native) |
| Auth | `lucia-auth` or `better-auth` |
| ORM | `drizzle-orm` (lightweight, TypeScript-first) |
| API client | `ofetch` or native `fetch` |