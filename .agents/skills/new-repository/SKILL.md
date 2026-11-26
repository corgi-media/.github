---
name: new-repository
description: Initialize a new Corgi Media repository and scaffold its L1 AGENTS.md, .agents/ reference files, bilingual READMEs, Rust workspace guardrails, and reusable CI workflow.
---

# Initialize a New Repository

Use this skill when creating a new repository under `corgi-media` or promoting a placeholder repository (such as `corgi-media`) into an active Cargo workspace.

## Inputs and preconditions

- Determine repository role and license: `MIT` for reusable libraries, `GPL-3.0-only` for server applications.
- Determine scope: placeholder-only (no `Cargo.toml` yet) or active Rust workspace.
- Never run `git commit`, `git tag`, `git remote`, or `git push` unless explicitly requested by the user.

## Procedure

1. **Repository skeleton**
   - Create `<repo>` (if missing) and run `git init` only if `.git` does not exist.
   - Add `LICENSE` (`MIT` or `GPL-3.0-only`) and `.gitignore`.
   - Add `README.md` and `README.zh-CN.md` with identical heading levels outside fenced code blocks.

2. **L1 `AGENTS.md` (`<= 60` lines, idiomatic English)**
   - First paragraph: link `https://github.com/corgi-media/.github/blob/main/AGENTS.md` and local `../.github/AGENTS.md` (read when present; fall back to local invariants in standalone checkouts, and report if full policy is needed and unreachable). Instruct agents to check ancestor directories for nested `AGENTS.md` before editing files.
   - `## Purpose` and `## Layout`: one-sentence scope boundary, directory table, and 1–2 existing golden files to mirror once representative modules exist.
   - `## Commands`:
     - **Fast loop**: doc lint for doc-only edits; `cargo check -p <crate>` and targeted `cargo test` for code edits (or doc lint only in placeholder repos).
     - **Final gate**: `cargo xtask ci` for code, contract, dependency, or CI changes.
   - `## Invariants`: at most 5 non-negotiable repository and standalone-clone rules, plus when to read `.agents/README.md`.

3. **`.agents/` directory (required once `Cargo.toml` exists; omit in empty placeholders)**
   - Create `README.md` (`<= 30` lines) with a `| File | Read when |` markdown-link table matching line 1 (`<!-- Read when: ... -->`) of each static file, plus links to any `.agents/skills/<name>/SKILL.md`.
   - Create `architecture.md` (`<= 80` lines), `conventions.md` (`<= 50` lines), and `decisions.md` (`<= 120` lines, 4-line entries). Add `workflow.md` (`<= 45` lines) or `glossary.md` (`<= 50` lines) only when needed.
   - Never copy exact Rust function signatures into `architecture.md`, never hardcode item or endpoint counts, and never leave `TODO`/`TBD`/`FIXME`/`XXX` placeholders.

4. **Rust workspace and CI (when `Cargo.toml` exists)**
   - Set `edition = "2024"` and `rust-version = "1.85"` in `[workspace.package]`.
   - Configure `[workspace.lints]` (`unsafe_code = "forbid"`, `missing_docs = "deny"`, Clippy `unwrap_used`, `expect_used`, `panic`, `wildcard_imports`, `allow_attributes_without_reason = "deny"`), `clippy.toml` test exemptions, and `deny.toml`.
   - Add `.cargo/config.toml` with the `xtask` alias only, `xtask` implementing `fmt`, `lint`, `test`, `deny`, `agents-lint`, and `ci`, and `.github/workflows/ci.yml` calling `corgi-media/.github/.github/workflows/rust.yml@main`.
   - Register the repository's dependency row in `.github/.agents/README.md`.

5. **Verification**
   - Run `.github/scripts/agents-lint.sh <repo>` (and `cargo xtask ci` for Rust workspaces) and fix all reported issues.
