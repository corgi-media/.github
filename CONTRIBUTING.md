# Contributing

## Before you start

- For a bug, open an issue with steps to reproduce, expected and actual behavior, and versions.
- For a feature or API change, open an issue first and wait for agreement before writing code.

## Pull requests

1. Branch from `main`.
2. Run the checks for your change.
   - For code, contract, dependency, or CI changes in a Rust workspace, run `cargo xtask ci` from that workspace.
   - For documentation changes or repositories without a Cargo workspace, run `bash scripts/agents-lint.sh <repo-dir>` from the `corgi-media/.github` checkout.
   - For changes to the documentation lint or its tests, also run `bash scripts/test-agents-lint.sh` from that checkout.
3. Add tests for behavior you add or fix.
4. Update `README.md`, `README.zh-CN.md`, and `AGENTS.md` when behavior they describe changes.
5. Use a Conventional Commits title, for example `feat(tmdb): add trending endpoint` or `fix(core)!: rename Error variant`.

## Rules

- Code, comments, tests, and commit messages are in English.
- Keep each pull request to one change.
- By contributing, you agree to license your work under the license in the repository's `LICENSE` file.

## Using coding agents

Agents read `AGENTS.md` in each repository. Review agent output as you would your own code.
