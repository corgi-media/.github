<!-- Read when: Running checks, linking sibling checkouts, or releasing crates. -->
# Workflow

## Checks

- Run `cargo xtask ci` from the Rust workspace for code, contract, dependency, or CI changes. See its `AGENTS.md` for prerequisites and targeted commands, and its `xtask` for the checks it runs.
- For documentation changes or repositories without a Cargo workspace, run `bash scripts/agents-lint.sh <repo-dir>` from the organization checkout.

## Cross-repository dependencies

- Downstream manifests declare `version = "0.1.0"`. Pre-release CI can also use a pinned Git commit that the runner can fetch.
- Keep cross-repository paths in the parent container's untracked `.cargo/config.toml`. Use `[patch.crates-io]` entries there to resolve unpublished organization crates. Repository-level `.cargo/config.toml` files hold the `xtask` alias only.
- Without local patches or a Git reference, downstream builds need the matching upstream versions on crates.io.

## Releases

Publish `corgi-http` before `corgi-tmdb`. Verify downstream dependency resolution in a clean checkout after the matching upstream versions are available on crates.io. Release automation with `release-plz` is planned.
