# ZeroHarm Enterprise Suite (Rust) - Master Design System (`DESIGN.md`)

- **Platform:** ZeroHarm Enterprise Suite (migrated 1:1 from `teras360` / `zeroharm`)
- **Stack:** Rust (`Axum` + `Askama` HTML Templates + `SQLx` PostgreSQL) + Flutter Mobile (`teras360-mobile`)
- **Status:** Authoritative Design & Anti-Slop Standard for all 15 modules.
- **Core Rule:** Preserve 100% of `teras360` visual identity, layout, and user muscle memory while strictly enforcing Anti-Slop craft guardrails.

---

## 1. Identity & Design Dials

- **Character:** Field-ready industrial precision. Scannable in under 5 seconds under harsh outdoor light, honest live operational data, zero decorative clutter.
- **Dials:**
  - `ENERGY 2` (confident, structured, calm chrome)
  - `RHYTHM 2` (clear card-to-list hierarchy, 4px spacing grid)
  - `MOTION 1` (purposeful micro-feedback only; stops under `prefers-reduced-motion`)
- **Focal Restraint:** Keep navigation, backgrounds, borders, and body text on a calm neutral ramp. Put vivid color into at most 1 to 2 meaningful focal moments per screen (KPI status, risk chart, or primary CTA).

---

## 2. Color Tokens (100% Preserved from TERAS360)

| Role | Light Mode | Dark Mode | Purpose |
| :--- | :--- | :--- | :--- |
| **Canvas** | `#F6F8FC` | `#0E1114` | Page background ground plane |
| **Surface** | `#FFFFFF` | `#161A1F` | Primary cards, sheets, navigation bar |
| **Border Hairline** | `#E2E8F0` | `#262C34` | `1px` crisp structural boundaries (`>= 3:1` non-text contrast) |
| **Ink Primary** | `#0F172A` | `#F8FAFC` | Headings, KPI figures, body text (WCAG AA `>= 4.5:1`) |
| **Ink Muted** | `#5B636E` | `#94A3B8` | Metadata, secondary labels |
| **Primary Accent (Cobalt)** | `#1D63ED` | `#3B82F6` | Active navigation, primary actions, Safe Man-Hours, focus ring |
| **Safe / Zero Harm (Emerald)** | `#10B981` | `#34D399` | TRIFR `0.00`, Closed/Completed states, positive trends |
| **Warning (Amber)** | `#F59E0B` | `#FBBF24` | `2FA: Off` badge, Medium risk, Safety Flash alerts |
| **Danger (Crimson)** | `#EF4444` | `#F87171` | High/Extreme risk, Open/Overdue items, destructive actions |

---

## 3. Typography (`better-typography`)

- **Interface Font:** `'Plus Jakarta Sans', 'Inter', -apple-system, BlinkMacSystemFont, sans-serif` (weights `400, 500, 600, 700, 800`; never use weights `100-300` below `28px`).
- **Monospace Partner:** `'IBM Plex Mono', ui-monospace, monospace` (for IDs, timestamps, permit numbers, license codes, and audit logs).
- **KPI Figures:** `font-weight: 800`, `letter-spacing: -0.02em`, `font-variant-numeric: tabular-nums`.
- **Unitless Line-Height by Role:**
  - Display: `1.08` to `1.12`
  - Headings: `1.2` to `1.3` (`text-wrap: balance`)
  - Body prose: `1.5` to `1.6` (`text-wrap: pretty`, max measure `60ch` to `75ch`)
- **Letter-Spacing in `em`:** Headings `>= 24px` use `-0.01em` to `-0.03em`; micro uppercase labels `<= 14px` use `0.05em`; body stays `0`.
- **Copywriting Standard:** Direct, human Indonesian or English via centralized `id.json` / `en.json`. Sentence case on headings and labels. Zero em dashes (`U+2014`), zero exclamation marks in UI chrome, zero generic CTAs (`Get Started`, `Learn More`), zero hype buzzwords (`seamless`, `supercharge`, `effortless`, `unlock`, `magic`).

---

## 4. Surfaces, Radii & Icons (`better-ui`)

- **Concentric Corner Radius:** Whenever a rounded child sits inside a padded rounded parent (`padding <= 24px`), enforce `outerRadius = innerRadius + padding` (example: `8px` button inside `4px` segmented track requires `12px` outer track).
- **Shadows vs Borders:** Use soft neutral layered shadows for floating elevation (modals, dropdowns); reserve `1px` hairlines for cards, dividers, table cells, and form inputs.
- **Image Outlines:** Give uploaded evidence photos and avatars a subtle `1px` inset outline in pure black/white alpha (`oklch(0 0 0 / 0.1)` light, `oklch(1 0 0 / 0.1)` dark).
- **Single Icon System:** Use one consistent outline icon set (Lucide / Feather style), `16px-18px`, `1.5px` stroke, `currentColor` only. Never use emojis as UI icons.

---

## 5. Layout, Reflow & Accessibility (`better-layout`)

1. **4px Spatial Grid:** All margins, paddings, and gaps sit on a 4px grid. Gap between distinct groups must be at least `2x` the gap inside a group.
2. **Three Reflow States:** Phone (`< 640px`, single-column or 2-column compact KPI), Tablet (`640px to 1024px`, 2-column grid), Desktop (`> 1024px`, multi-column workspace).
3. **Viewport & Overflow Guardrails:**
   - Use `width: 100%` (never `100vw`) and `100dvh` (never rigid `100vh`).
   - Use `minmax(0, 1fr)` on CSS Grid tracks and `min-width: 0` on flex children holding text or tables.
   - Use `min-height` (never fixed `height`) on text containers.
   - Set `scroll-padding-block-start` equal to sticky header height (`5rem`).
   - Set `overscroll-behavior: contain` on scrollable modals, drawers, and sidebars.
4. **Touch & Keyboard Accessibility:**
   - Minimum `44x44px` hit box for interactive buttons, icon triggers, and nav items.
   - Maximum 3 functional badges per feed/list card on mobile.
   - Visible `2px solid #1D63ED` `:focus-visible` ring on all controls.
   - Native `<button>` and `<a href>` only (never clickable `<div>`). Mandatory `alt` on every `<img>`.
   - Wrap hover-only styles in `@media (hover: hover)` and set `-webkit-tap-highlight-color: transparent`.

---

## 6. Motion & Interaction (`emil-design-eng`)

- **Animate by Frequency:**
  - `100+x/day` (tab switches, keyboard shortcuts, filter toggles): No animation.
  - `Tens of times/day` (hover states, list row selection): Fast `120ms-160ms` with `ease-out`.
  - `Occasional` (modals, drawers, toasts, popovers): Smooth `180ms-240ms` with `ease-out`.
- **Explicit Properties Only:** Animate only `transform`, `opacity`, or `background-color`. Never use `transition: all`.
- **Tactile Feedback:** Buttons scale to `0.98` on `:active`. Popovers enter from `scale(0.95); opacity: 0` with `transform-origin` anchored to the trigger.
- **Reduced Motion:** Disable non-essential transitions under `@media (prefers-reduced-motion: reduce)`.

---

## 7. Hard Anti-Slop Bans (Instant Fail in Code Review)

- Generic purple/violet gradients, neon borders, aurora blobs, or radial glow washes.
- Gradient text on headings, colored box-shadow glows, or pulsing/bouncing decorative badges (`animate-pulse`, `animate-ping`, `animate-bounce`).
- Emojis inside UI labels, buttons, or headers.
- Fabricated fallback KPI figures (always show real PostgreSQL data or an honest Empty / Loading / Error state).
- Direct inline style hacks that break dark mode tokens or concentric radii.
