<!-- GENERATED-DO-NOT-EDIT — composite detector-health document derived from committed state (watcher-liveness state + surface registry + lineage coverage map + drift baselines). Regenerate: python3 scripts/detector-health.py. Normative spec: 000-docs/057-AT-SPEC-detector-health-composite-dashboard-2026-06-12.md -->

# Detector health

## Verdict: HEALTHY

All composite-predicate conditions pass:

- ok `watcher-run-recent` — last successful watcher run 2026-12-19T09:10:29Z was 0.0h ago (max gap 26h)
- ok `no-fetch-error-streaks` — all 16 tracked surfaces under the streak threshold (3)
- ok `coverage-at-target` — 16/16 registered surfaces monitored (100.0% of target 100%)

Lineage: 11 surfaces adopted, 12 divergences outstanding, 0 convergence triggers fired. Evaluated at 2026-12-19T09:10:33Z.

## Drift table (per registered surface)

| Surface | Contract | Monitored | Baseline | Error streak | Adopted | Divergences outstanding |
|---|---|---|---|---|---|---|
| agentskills-spec | skill-frontmatter | yes | `acbdc4d59714…` | 0 | yes | 7 |
| anthropic-engineering | cross-cutting-signal | yes | `80fd69e24b9a…` | 0 | — | 0 |
| claude-code-changelog | version-signal | yes | `faa8db863f2d…` | 0 | — | 0 |
| claude-code-npm | version-signal | yes | `f42d47ba610d…` | 0 | — | 0 |
| claude-code-releases | version-signal | yes | `556b4faba702…` | 0 | — | 0 |
| claude-hooks | hook-config | yes | `0fd22f67c5a2…` | 0 | yes | 1 |
| claude-settings | hook-config | yes | `63e45fbd2d39…` | 0 | yes | 0 |
| claude-slash-commands | skill-frontmatter | yes | `7af61d2cbe42…` | 0 | — | 0 |
| mcp-releases | mcp-config | yes | `1b180712c47f…` | 0 | yes | 0 |
| mcp-schema-ts | mcp-config | yes | `f39b6b00de6a…` | 0 | yes | 1 |
| mcp-spec-docs | mcp-config | yes | `41df5053aac2…` | 0 | yes | 0 |
| platform-skills-overview | skill-frontmatter | yes | `fa9bb31497ca…` | 0 | yes | 0 |
| plugin-marketplaces | marketplace-catalog | yes | `e8400d2bef0c…` | 0 | yes | 1 |
| plugins-reference | plugin-manifest | yes | `845982678a9b…` | 0 | yes | 1 |
| skills-releases | skill-frontmatter | yes | `8ab0fc2a54fa…` | 0 | yes | 0 |
| sub-agents | agent-definition | yes | `83365c08279b…` | 0 | yes | 1 |
