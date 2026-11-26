<!-- Read when: AGENTS.md does not answer the question. -->

| File | Read when |
|---|---|
| [workflow.md](workflow.md) | Running checks, linking sibling checkouts, or releasing crates |
| [glossary.md](glossary.md) | Naming a public type, module, field, or documentation section |
| [decisions.md](decisions.md) | Changing toolchain, license, CI, versioning, or governance |
| [skills/new-repository/SKILL.md](skills/new-repository/SKILL.md) | Initializing a repository or scaffolding its agent documentation |

## Dependency boundaries

`From` may depend only on organization repositories listed in `To`.

| From | To |
|---|---|
| `corgi-http` | none in this organization |
| `corgi-tmdb` | `corgi-http` |
| `corgi-media` | `corgi-http`, `corgi-tmdb` |
