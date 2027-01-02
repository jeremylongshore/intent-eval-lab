<!-- GENERATED-DO-NOT-EDIT — composite detector-health document derived from committed state (watcher-liveness state + surface registry + lineage coverage map + drift baselines). Regenerate: python3 scripts/detector-health.py. Normative spec: 000-docs/057-AT-SPEC-detector-health-composite-dashboard-2026-06-12.md -->

# Detector health

## Verdict: HEALTHY

All composite-predicate conditions pass:

- ok `watcher-run-recent` — last successful watcher run 2027-01-02T09:10:47Z was 0.0h ago (max gap 26h)
- ok `no-fetch-error-streaks` — all 16 tracked surfaces under the streak threshold (3)
- ok `coverage-at-target` — 16/16 registered surfaces monitored (100.0% of target 100%)

Lineage: 11 surfaces adopted, 12 divergences outstanding, 0 convergence triggers fired. Evaluated at 2027-01-02T09:10:50Z.

## Drift table (per registered surface)

| Surface | Contract | Monitored | Baseline | Error streak | Adopted | Divergences outstanding |
|---|---|---|---|---|---|---|
| agentskills-spec | skill-frontmatter | yes | `acbdc4d59714…` | 0 | yes | 7 |
| anthropic-engineering | cross-cutting-signal | yes | `80fd69e24b9a…` | 0 | — | 0 |
| claude-code-changelog | version-signal | yes | `41c273f528b0…` | 0 | — | 0 |
| claude-code-npm | version-signal | yes | `579cfeba8119…` | 0 | — | 0 |
| claude-code-releases | version-signal | yes | `556b4faba702…` | 0 | — | 0 |
| claude-hooks | hook-config | yes | `80d52791e338…` | 0 | yes | 1 |
| claude-settings | hook-config | yes | `0f94eb4bb232…` | 0 | yes | 0 |
| claude-slash-commands | skill-frontmatter | yes | `d6488dd72290…` | 0 | — | 0 |
| mcp-releases | mcp-config | yes | `1b180712c47f…` | 0 | yes | 0 |
| mcp-schema-ts | mcp-config | yes | `8233618adbe9…` | 0 | yes | 1 |
| mcp-spec-docs | mcp-config | yes | `7cf3121ff2db…` | 0 | yes | 0 |
| platform-skills-overview | skill-frontmatter | yes | `87bbc8041462…` | 0 | yes | 0 |
| plugin-marketplaces | marketplace-catalog | yes | `7e83dcea68ee…` | 0 | yes | 1 |
| plugins-reference | plugin-manifest | yes | `3330f6163921…` | 0 | yes | 1 |
| skills-releases | skill-frontmatter | yes | `8ab0fc2a54fa…` | 0 | yes | 0 |
| sub-agents | agent-definition | yes | `1b612cc21c76…` | 0 | yes | 1 |
