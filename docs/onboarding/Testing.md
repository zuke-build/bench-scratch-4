# Testing

- Core guide: `docs/Testing Guide.md`
- Language: `.cursor/rules/omit-should-in-tests.mdc`
- Patterns: `.cursor/rules/vitest-expect-typeof.mdc`, `.cursor/rules/test-file-organization.mdc`, `.cursor/rules/test-import-patterns.mdc`

## Test Commands

```bash
pnpm test:packages      # Unit tests for packages only
pnpm test:integration   # Integration tests
pnpm test:e2e           # End-to-end tests
pnpm test:all           # All tests (packages + examples + integration + e2e)
pnpm coverage:packages  # Coverage for packages only
```

## CI

CI runs on pull requests via GitHub Actions (`.github/workflows/ci.yml`):

- **lint**: Runs with no dependencies
- **build**: The only job that runs `pnpm build`. It uploads Turbo's local task cache (`.turbo/cache`) as the `turbo-cache` artifact of the run
- **typecheck**, **fixtures**, **test**, **test-e2e**, **test-integration**, **coverage**: Run after build. Each restores that cache with `gh run download`, then runs `pnpm build`, which replays the outputs from the cache instead of recompiling. Test tasks are `cache: false` in `turbo.json`, so tests always really run
- **test**, **test-e2e**, **test-integration**, **coverage** require the Postgres service

Environment: Node 24.13.0, pnpm 10, Postgres 15. `TEST_TIMEOUT_MULTIPLIER=2` in CI.
