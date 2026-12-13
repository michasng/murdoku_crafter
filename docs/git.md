# Git Instructions

- **Atomic Commits**: Make changes in the smallest cohesive increments that leave the project usable
- Run all hooks and checks; never bypass them (e.g. `--no-verify`)
- Only push, merge, or rewrite Git history when explicitly asked

## Follow [Conventional Branch](https://conventionalbranch.org/)

- `<type>/<description>`
- Types: `feat/`, `fix/`, `hotfix/`, `release/`, `chore/`
- Descriptions use lowercase alphanumerics, hyphens, and dots

## Follow [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/)

```
<type>: summary

[optional body]

[optional footer(s)]
```

### Types

Append `!` for a breaking change.

- `feat`: new user-facing capability or public API
- `fix`: bug fix in shipped code (not broken tests, CI, or docs)
- `refactor`: restructures code while preserving external behavior (never breaking)
- `perf`: improves performance while preserving external behavior
- `chore`: maintenance, tooling, config, or dependencies with no shipped behavior change
- `docs`, `test`, `ci`, `build`: changes scoped strictly to that area

### Extremely concise summary

- Name one change; needing `and` signals a missing unifying concept or a non-atomic commit to split
- Omit file names; the diff already shows them
- Put "why" and rationale in the body when needed

Bad: `feat: integrate SAML and OAuth authentication providers into the login page`
Good: `feat: add SSO to login page`

Bad: `fix: use fileURLToPath in check-frontmatter.mjs for Windows compatibility`
Good: `fix: use fileURLToPath for Windows`

Bad: `refactor: use composition in validators and simplify form handling`
Good: `refactor: compose validators` then `refactor: simplify form handling`
