<!-- GENERATED-DO-NOT-EDIT — composite detector-health document derived from committed state (watcher-liveness state + surface registry + lineage coverage map + drift baselines). Regenerate: python3 scripts/detector-health.py. Normative spec: 000-docs/057-AT-SPEC-detector-health-composite-dashboard-2026-06-12.md -->

# Detector health

## Verdict: HEALTHY

All composite-predicate conditions pass:

- ok `watcher-run-recent` — last successful watcher run 2026-12-12T09:14:30Z was 0.0h ago (max gap 26h)
- ok `no-fetch-error-streaks` — all 16 tracked surfaces under the streak threshold (3)
- ok `coverage-at-target` — 16/16 registered surfaces monitored (100.0% of target 100%)

Lineage: 11 surfaces adopted, 12 divergences outstanding, 0 convergence triggers fired. Evaluated at 2026-12-12T09:14:32Z.

## Drift table (per registered surface)

| Surface | Contract | Monitored | Baseline | Error streak | Adopted | Divergences outstanding |
|---|---|---|---|---|---|---|
| agentskills-spec | skill-frontmatter | yes | `acbdc4d59714…` | 0 | yes | 7 |
| anthropic-engineering | cross-cutting-signal | yes | `80fd69e24b9a…` | 0 | — | 0 |
| claude-code-changelog | version-signal | yes | `dd62e42013f3…` | 0 | — | 0 |
| claude-code-npm | version-signal | yes | `f238c88b5005…` | 0 | — | 0 |
| claude-code-releases | version-signal | yes | `556b4faba702…` | 0 | — | 0 |
| claude-hooks | hook-config | yes | `3613bb776d16…` | 0 | yes | 1 |
| claude-settings | hook-config | yes | `387cf0278f1b…` | 0 | yes | 0 |
| claude-slash-commands | skill-frontmatter | yes | `f05cb0d696cb…` | 0 | — | 0 |
| mcp-releases | mcp-config | yes | `1b180712c47f…` | 0 | yes | 0 |
| mcp-schema-ts | mcp-config | yes | `8cf7e2b82126…` | 0 | yes | 1 |
| mcp-spec-docs | mcp-config | yes | `3a36d199d1c7…` | 0 | yes | 0 |
| platform-skills-overview | skill-frontmatter | yes | `a136d153bec9…` | 0 | yes | 0 |
| plugin-marketplaces | marketplace-catalog | yes | `ad014020c483…` | 0 | yes | 1 |
| plugins-reference | plugin-manifest | yes | `35c2c5c58c78…` | 0 | yes | 1 |
| skills-releases | skill-frontmatter | yes | `8ab0fc2a54fa…` | 0 | yes | 0 |
| sub-agents | agent-definition | yes | `33791adc95fb…` | 0 | yes | 1 |
