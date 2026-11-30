<!-- Read when: Changing toolchain, license, CI, versioning, or governance. -->
# Decisions

Append-only. Supersede an entry by adding a new entry that names it; archive oldest entries into `decisions-archive-YYYY.md` when exceeding 80 lines.

## 2026-11-24 Toolchain
Decision: Rust edition 2024, MSRV 1.85, set as `rust-version` in every workspace and checked against the committed lockfile.
Reason: 1.85 is the first release supporting edition 2024.
Rejected: Edition 2021, which defers a migration that a new codebase avoids upfront.

## 2026-11-24 License and dependency guardrails
Decision: MIT for libraries (`corgi-http`, `corgi-tmdb`) and `.github`; GPL-3.0-only for `corgi-media`, enforced mechanically with `cargo-deny` and `xtask` boundary checks.
Reason: Libraries stay usable in any project while the server stays open source, without relying on manual review alone.
Rejected: A single license across libraries and server, or prose-only license rules without mechanical checks.

## 2026-11-24 Versioning and release
Decision: SemVer from `0.1.0`, Conventional Commits, and `release-plz`, publishing in dependency order outside routine PR checks.
Reason: Commit types drive version bumps and changelogs deterministically.
Rejected: Manual tags and changelogs, which drift from commits.

## 2026-11-24 Shared CI
Decision: Reusable `.github/workflows/rust.yml` runs `cargo xtask ci` using scripts from the caller's pinned `.github` ref; `docs.yml` lints `.github` and runs lint test fixtures.
Reason: Workflow logic and `agents-lint.sh` stay version-locked in one place.
Rejected: Per-repository CI copies or unpinned cross-repository script fetches.

## 2026-11-24 Command entry
Decision: `cargo xtask` (`fmt`, `lint`, `test`, `deny`, `agents-lint`, `ci`) is the unified task runner in Rust repositories, paired with fast `cargo check`/`cargo test` inner loops.
Reason: Local checks and CI execute identical gates while keeping iteration fast.
Rejected: External task runners (`make`, `just`) outside the Rust toolchain.

## 2026-11-24 Agent documentation and skills
Decision: Root and nested `AGENTS.md` hold always-on and directory rules; `.agents/` holds indexed static references plus `.agents/skills/<name>/SKILL.md` for multi-step SOPs.
Reason: Aligns with `AGENTS.md` and Agent Skills progressive disclosure while ensuring standalone repository checkouts stay usable.
Rejected: Bloated single-file instructions, or banning `.agents/skills/` subdirectories.

## 2026-11-24 Human documentation
Decision: `README.md` and `docs/` in English with `*.zh-CN.md` translations matching heading hierarchy.
Reason: English stays canonical while `agents-lint.sh` detects structural drift mechanically.
Rejected: Mixing two languages in one file.

## 2026-11-24 Cross-repository dependencies
Decision: Manifests declare `version = "0.1.0"` with `[patch.crates-io]` in the parent container `.cargo/config.toml` until `corgi-http` publishes; exits once crates.io resolution passes in clean checkouts.
Reason: Builds offline without uncommitted git tags or cross-repository `path` entries, while keeping manifests in publishable form.
Rejected: Cross-repository `path` dependencies or unresolvable pre-push git tags.

## 2026-11-24 Community files
Decision: Keep `CONTRIBUTING.md` and `SECURITY.md` (each at most 30 lines); omit `CODE_OF_CONDUCT.md`.
Reason: Matches the governance footprint of a focused personal open-source project.
Rejected: Boilerplate community files with no moderation process behind them.

## 2026-11-26 Repository checks and shared CI
Supersedes the 2026-11-24 entries for Command entry and Shared CI.
Rust workspaces share the `cargo xtask ci` entry point. Each workspace defines its checks in its own `xtask`.
The reusable Rust workflow loads the lint script from the commit that defines the job. The organization docs workflow runs the lint and its self-tests.

## 2026-11-26 Release plan and local dependency resolution
Supersedes the 2026-11-24 entries for Versioning and release and Cross-repository dependencies.
Use SemVer starting at `0.1.0` and Conventional Commits. Publish `corgi-http` before its dependents, outside routine PR checks. Release automation with `release-plz` is planned.
Use local `[patch.crates-io]` entries to resolve unpublished organization crates. Standalone registry builds can resolve them once the matching versions are published.

## 2026-11-30 Server license

Supersedes the server license in the 2026-11-24 License and dependency guardrails entry.
License `corgi-media` under `AGPL-3.0-only` so users of modified server instances can obtain the corresponding source under section 13. Use `MIT` for the libraries and `.github` and retain the dependency boundaries.
