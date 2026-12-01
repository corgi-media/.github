---
name: new-repository
description: Set up a Corgi Media repository or add the first Cargo workspace to an existing repository.
---

# Set up a Corgi Media repository

1. Apply the [organization rules](../../org-rules.md). Add the appropriate license and paired English and Chinese READMEs. Add the `<!-- BEGIN CORGI-ORG-RULES -->` / `<!-- END CORGI-ORG-RULES -->` block to the repository's `AGENTS.md` and run `./scripts/sync-org-rules.sh --apply` from `.github`. Include only the checks a contributor can run now.
2. Add directory guidance or a task reference only when there is a repository-specific decision to explain.
3. For a Rust workspace, use the organization library workspaces as examples for Cargo edition and MSRV, workspace lints, dependency checks, and the `cargo xtask` alias. Keep the workspace-specific checks in its own `xtask`. For a public Rust library crate, also apply [rust-api-rules.md](../../rust-api-rules.md).
4. Call the [shared Rust workflow](../../../.github/workflows/rust.yml) from the repository's CI workflow. Verify the workspace with `cargo xtask ci`.
