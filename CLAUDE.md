# =============================================================================
# Claude Code Global Settings
# ~/.claude/settings.json is auto-managed; this is CLAUDE.md for project defaults
# Place this in your home directory or project root
# =============================================================================

## Project Conventions

- Use TypeScript with strict mode enabled
- Use ESM imports (not CommonJS require)
- Prefer `const` over `let`; never use `var`
- Use async/await over raw Promises
- Write descriptive variable names; avoid single-letter vars except in loops
- Add JSDoc comments for public functions
- Use Biome for linting and formatting (not ESLint/Prettier)
- Use `pnpm` as the package manager (not npm or yarn)

## Python Conventions

- Use Python 3.12+ features
- Type hints on all function signatures
- Use `ruff` for linting and formatting
- Use `uv` for dependency and project management
- Prefer f-strings over .format()

## Testing

- Write tests alongside implementation
- Use Vitest for TypeScript, pytest for Python
- Aim for meaningful tests, not coverage numbers

## Git

- Write conventional commit messages (feat:, fix:, chore:, docs:, refactor:)
- Keep commits atomic — one logical change per commit
