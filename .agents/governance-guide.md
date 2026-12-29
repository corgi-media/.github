# Agent governance guide

On-demand reference for maintaining and evolving Corgi Media's agent instructions, skills, and deterministic checks.

## Core principles

- **Separate authorship from runtime visibility**: Author shared rules once in [org-rules.md](org-rules.md) and propagate them into each repository's `AGENTS.md` via `scripts/sync-org-rules.sh`. Standalone single-repo sandboxes cannot traverse above the Git root or fetch sibling/remote files.
- **Prefer deterministic gates over prose**: Move any mechanically checkable rule into `Cargo.toml` lints, `deny.toml`, or `cargo xtask ci` (Anthropic Claude Code Best Practices, HumanLayer, OpenAI Harness Engineering).
- **Keep always-on context minimal**: Repository overviews and auto-generated `/init` files increase cost without improving task success (ETH Zurich `arXiv:2602.11988v3`, Chroma Context Rot).
- **Index on-demand docs explicitly**: Relying on agents to discover unindexed skills or docs fails frequently (Vercel `AGENTS.md` vs Skills eval). Keep a short `Read when` index in each repository's `AGENTS.md`.
- **Keep skills vertical, not horizontal**: Use `.agents/skills/` only for multi-step, explicitly triggered workflows (Agent Skills spec), never for always-on coding constraints.

## Rules hygiene (admission criteria)

Require an explicit user request before changing agent instructions or files under `.agents/`. A review or feature request alone does not authorize edits. Report suggested changes separately.

Even with authorization, add a new rule to `AGENTS.md` or `org-rules.md` only when all four hold (`zed-industries/zed`):

1. **Not self-evident**: Agents cannot discover it from code or `cargo xtask ci`.
2. **Observed failure or hard contract**: Backed by a real mistake or a high-cost architectural/security boundary.
3. **Scoped and durable**: Placed at the narrowest applicable layer (workspace container, org, repo, or crate) without status prose or brittle symbol names.
4. **No duplication**: Omit constraints already enforced by types, tests, configuration, or component defaults.

## Gradual adoption backlog

Adopt items below only when triggered by real needs or observed mistakes.

### 1. Deterministic gates (zero context cost)

- `allow_attributes = "deny"` alongside `allow_attributes_without_reason = "deny"` in `[workspace.lints.clippy]` to require `#[expect(..., reason = "...")]` (`astral-sh/uv`).
- `wildcard_enum_match_arm = "deny"` on crates where exhaustive `match` matters (`astral-sh/uv`, `qdrant/qdrant`).
- `cargo tree` dependency boundary checks in `corgi-media/xtask` once the server workspace defines internal crate layers.

### 2. High-signal rules (add one by one on first observed mistake)

- **Red/green bug-fix tests** (`org-rules.md`): `Bug fixes require a test that fails before the fix.` (`biomejs/biome`, `oven-sh/bun`).
- **Evidence before claims** (`org-rules.md`): `Read the file before claiming a symbol or behavior exists.` (`biomejs/biome`).
- **Cargo hygiene** (Rust repos): `Use cargo update -p <crate> --precise <version>; avoid cargo clean and --release for routine checks.` (`astral-sh/uv`, `nushell/nushell`, `qdrant/qdrant`).
- **Struct initialization** (Rust repos): `Avoid ..Default::default() on internal structs so new fields fail to compile.` (`qdrant/qdrant`).
- **Tokio runtime hygiene** (`corgi-media` once async code exists): `Never create nested Tokio runtimes, call block_on in async code, or hold blocking locks across .await; keep async lock critical sections short.` (`rustdesk/rustdesk`).

### 3. Future `corgi-media` boundaries and vertical skills

- **Core/plugin isolation** (when adding plugins): Keep plugin-specific names out of core comments/docs (`discourse/discourse`); document explicit plugin lifecycle hooks and forbid exporting third-party types (`caddyserver/caddy`).
- **Auth and privacy guardrails** (when adding users/storage): Parameterized SQL, no bypassed auth checks, no personal media paths or credentials in logs/fixtures.
- **Candidate skills** (`.github/.agents/skills/`):
  - `code-review`: Diff-first review checklist (contracts, redaction, `#[cfg]` matrix, `xtask ci` evidence, P1/P2/P3 output).
  - `release-check`: Read-only pre-publish check (uncommented `[patch.crates-io]` guard, crates.io upstream order, `release-plz.toml`, `cargo xtask ci`, `cargo publish --dry-run`).

## Anti-patterns to avoid

- Auto-generating `AGENTS.md` via `/init` or duplicating directory trees and `README.md`.
- Moving always-on coding rules into model-triggered skills.
- Pre-creating empty `docs/` or `.agents/` directories before real content exists.
