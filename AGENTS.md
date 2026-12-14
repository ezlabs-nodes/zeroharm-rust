# AGENTS.md - Mandatory Engineering & Anti-Slop Rules for `zeroharm-rust`

Every AI agent and developer working inside `c:\laragon\www\zeroharm-rust` MUST follow these rules without exception.

---

## 1. Anti-Slop & Design Craft Enforcement (Non-Negotiable)

Always obey `DESIGN.md` in this directory. Instant-fail violations:
- **No AI visual slop:** Never add generic purple/violet gradients, neon borders, aurora blobs, radial glow washes, gradient text on headings, or colored box-shadow glows.
- **No decorative motion:** Never use `animate-pulse`, `animate-ping`, `animate-bounce`, or `transition: all`. Only animate explicit properties (`transform`, `opacity`, `background-color`) with `ease-out` (`120-240ms`), and respect `prefers-reduced-motion: reduce`.
- **No emoji icons or hype copy:** Never use emojis as UI icons. Never use em dashes (`U+2014`), exclamation marks in UI chrome, or hype words (`seamless`, `supercharge`, `effortless`, `unlock`, `magic`). Use direct, human Indonesian or English sentence case.
- **Strict CSS hygiene:** Enforce concentric corner radii (`outer = inner + padding`), `tabular-nums` on all KPIs/numbers/timestamps, `minmax(0, 1fr)` on grids, `min-width: 0` on flex text children, `100dvh` (never `100vh`), `width: 100%` (never `100vw`), `44x44px` minimum touch targets, and max 3 badges per mobile card.
- **Data honesty:** Never render fabricated fallback KPI numbers. Show real PostgreSQL query results or an honest Empty / Loading / Error state.

---

## 2. 100% Feature Parity & Design Preservation Rules

- **Do not redesign `teras360`:** Preserve the exact layout, color tokens, workflows, and terminology from `c:\laragon\www\teras360`.
- **Parity Manifest first:** Before coding any module in Rust, generate its feature inventory in `docs/parity-manifests/<module>.md` covering all routes, forms, SQL tables, roles, exports, and Flutter API responses.
- **Flutter API stability:** Keep JSON field names and status contracts compatible with `c:\laragon\www\teras360-mobile`.

---

## 3. Rust & PostgreSQL Security Discipline

- **100% English Schema Naming (Mandatory):** Every PostgreSQL table, column, index, constraint, and enum value MUST use clean international English `snake_case` (e.g., `users`, `licenses`, `audit_logs`, `ohs_hazards`, `ohs_permits`, `hrms_employees`). Never create Indonesian or legacy unused tables/columns.
- **Hardened PostgreSQL RLS:** Every tenant-scoped table MUST have `ENABLE ROW LEVEL SECURITY`, `FORCE ROW LEVEL SECURITY`, and policies with both `USING` and `WITH CHECK`. `audit_logs` must remain immutable (no `UPDATE`/`DELETE`).
- **PostgreSQL only via `SQLx`:** Never construct SQL strings with `format!()` for user inputs. Always use parameterized `$1, $2` bindings.
- **Tenant & Role isolation:** Enforce authentication middleware, RBAC checks, and PostgreSQL RLS context on every protected route.
- **Zero hardcoded secrets:** Never put DB passwords, SMTP credentials, JWT secrets, or API keys in Rust source files. Load exclusively from `.env`.
- **Password migration compatibility:** Support verifying legacy PHP `bcrypt` hashes on login and transparently upgrading them to `Argon2id`.
- **Clean compilation:** Every milestone must pass `cargo check --workspace` and `cargo test --workspace` with zero errors.

---

## 4. Folder Discipline

- Never dump loose scripts, `.zip` files, or `.json` logs into `public/` or the repo root.
- Place Rust code strictly inside `crates/zh-*`, SQL migrations in `migrations/`, Askama HTML in `templates/`, public static assets in `public/`, private uploads in `storage/uploads/`, and migration helpers in `scripts/`.
