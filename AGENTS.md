# Corgi Media `.github` repository

- Create, edit, move, or delete any `AGENTS.md` or content under `.agents/` only when the user explicitly requests those changes. Otherwise, propose improvements separately.
- Edit shared organization rules only in [org-rules.md](.agents/org-rules.md), then run `./scripts/sync-org-rules.sh --apply` from this repository to propagate to sibling repositories.
- Keep [org-rules.md](.agents/org-rules.md) minimal (only hard rules needed across every repository).
- Write repository artifacts in plain, concise technical English; pair `profile/README.md` with a concise Simplified Chinese (`profile/README.zh-CN.md`) translation using matching heading levels. Keep replies concise, technical, and in the user's language; skip filler.
- Use Conventional Commits. Never commit, tag, create remotes, or push unless explicitly requested.

## Read when

- Creating a repository or initializing a Cargo workspace -> [new-repository skill](.agents/skills/new-repository/SKILL.md)
- Designing public Rust library APIs -> [rust-api-rules.md](.agents/rust-api-rules.md)
- Naming public concepts or Chinese translations -> [glossary.md](.agents/glossary.md)
- Evolving agent rules, lints, or skills -> [governance-guide.md](.agents/governance-guide.md)
