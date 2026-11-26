# AGENTS.md

Organization-wide rules for every repository under https://github.com/corgi-media.
Repository `AGENTS.md` files add local rules and never override these.
On entering a repository, read its root `AGENTS.md`; before editing a file, check every ancestor directory down to it for nested `AGENTS.md` files.

## Repositories

| Repository | Role |
|---|---|
| `.github` | Organization profile, community files, shared CI, these rules |
| `corgi-http` | Transport-agnostic HTTP contract layer |
| `corgi-tmdb` | Typed TMDB v3 SDK built on `corgi-http` |
| `corgi-media` | Media server backend |

## Context map

| Need | Read |
|---|---|
| Governance, workflows, terminology, or decisions | [.agents/README.md](.agents/README.md) |
| Repository purpose and usage for humans | `README.md`, `docs/` |

## Language

- Code, comments, doc comments, tests, logs, error messages, config, file names, commit messages, `AGENTS.md`, and `.agents/`: idiomatic English.
- Reply in the language of the user's latest message; ask when ambiguous.
- Follow [.agents/glossary.md](.agents/glossary.md) in public names and docs; preserve upstream API paths, JSON keys, and external citations verbatim.

## Documentation

- Tool configs (`[workspace.lints]`, `rustfmt.toml`, `clippy.toml`, `deny.toml`, `xtask`, CI) are authoritative for enforceable rules; Markdown keeps only entry commands and upfront boundary summaries.
- Directory-local rules live in nested `AGENTS.md`; multi-step SOPs live in `.agents/skills/<name>/SKILL.md`; remaining static context lives in `.agents/` and is indexed in `.agents/README.md`.
- `README.md` and `docs/` are bilingual: English `*.md` is canonical and `*.zh-CN.md` matches its heading hierarchy.
- Never put drafts or action items in `AGENTS.md` or `.agents/`. Confirmed temporary exceptions live in `decisions.md` with scope and exit criteria.

## Hard rules

- A new public trait requires a real extension point, documented caller/compatibility cost, and a `decisions.md` entry; a single-implementation trait requires a concrete external implementation scenario.
- Never expose `serde_json::Value`, `String` errors, or unstable third-party types in public APIs.
- Provide one way to construct or invoke each concept: never pair a builder with a multi-argument constructor.
- Name each Cargo feature after the top-level module it gates; state proc-macro re-exports and feature implications explicitly.
- When an upstream organization contract cannot express a downstream need, stop and propose the minimal upstream contract change; never bypass it with a parallel wrapper downstream.
- Mention, compare to, or cite no other media server project.
- Libraries are `MIT`, `corgi-media` is `GPL-3.0-only`; never depend on or copy code from `corgi-media` into a library.

## Commands

- Rust repositories: run targeted `cargo check -p <crate>` / `cargo test` while iterating; pass `cargo xtask ci` before finishing code, contract, dependency, or CI changes.
- Documentation: `scripts/agents-lint.sh <repo-dir>` from this repository.
- Commits follow Conventional Commits. Never commit, tag, create remotes, or push unless asked.
