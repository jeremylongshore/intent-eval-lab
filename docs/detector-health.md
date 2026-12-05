<!-- GENERATED-DO-NOT-EDIT — composite detector-health document derived from committed state (watcher-liveness state + surface registry + lineage coverage map + drift baselines). Regenerate: python3 scripts/detector-health.py. Normative spec: 000-docs/057-AT-SPEC-detector-health-composite-dashboard-2026-06-12.md -->

# Detector health

## Verdict: HEALTHY

All composite-predicate conditions pass:

- ok `watcher-run-recent` — last successful watcher run 2026-12-05T17:52:56Z was 0.0h ago (max gap 26h)
- ok `no-fetch-error-streaks` — all 16 tracked surfaces under the streak threshold (3)
- ok `coverage-at-target` — 16/16 registered surfaces monitored (100.0% of target 100%)

Lineage: 11 surfaces adopted, 12 divergences outstanding, 0 convergence triggers fired. Evaluated at 2026-12-05T17:52:59Z.

## Drift table (per registered surface)

| Surface | Contract | Monitored | Baseline | Error streak | Adopted | Divergences outstanding |
|---|---|---|---|---|---|---|
| agentskills-spec | skill-frontmatter | yes | `bf4137a70201…` | 0 | yes | 7 |
| anthropic-engineering | cross-cutting-signal | yes | `80fd69e24b9a…` | 0 | — | 0 |
| claude-code-changelog | version-signal | yes | `b53dd33432cc…` | 0 | — | 0 |
| claude-code-npm | version-signal | yes | `6b5323aaea82…` | 0 | — | 0 |
| claude-code-releases | version-signal | yes | `556b4faba702…` | 0 | — | 0 |
| claude-hooks | hook-config | yes | `d06f1bbe0e14…` | 0 | yes | 1 |
| claude-settings | hook-config | yes | `cad06e15f5fd…` | 0 | yes | 0 |
| claude-slash-commands | skill-frontmatter | yes | `365178ccb761…` | 0 | — | 0 |
| mcp-releases | mcp-config | yes | `1b180712c47f…` | 0 | yes | 0 |
| mcp-schema-ts | mcp-config | yes | `8cf7e2b82126…` | 0 | yes | 1 |
| mcp-spec-docs | mcp-config | yes | `2946caf3e165…` | 0 | yes | 0 |
| platform-skills-overview | skill-frontmatter | yes | `29342e762856…` | 0 | yes | 0 |
| plugin-marketplaces | marketplace-catalog | yes | `c1cea488a80f…` | 0 | yes | 1 |
| plugins-reference | plugin-manifest | yes | `7b23d4eec809…` | 0 | yes | 1 |
| skills-releases | skill-frontmatter | yes | `8ab0fc2a54fa…` | 0 | yes | 0 |
| sub-agents | agent-definition | yes | `de17da6fd2e1…` | 0 | yes | 1 |
