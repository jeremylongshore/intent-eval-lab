# 128 · AT · DECR — Platform direction: the trusted, statistically sound evidence and release-decision layer

| Field                 | Value                                                                                                                                                                                                                                                                                               |
| --------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Date**              | 2026-12-12                                                                                                                                                                                                                                                                                          |
| **Status**            | **ACCEPTED.** The acting head of board chose the direction, the reinforcement-learning (RL) scope and the audience order on 2026-12-12. This record writes that choice down and reconciles it with existing doctrine.                                                                               |
| **Routing**           | Acting-head decision. It creates no immutable artifact, so no Blueprint A § 2.3 Class 1 trigger fires here. The Class 1 decisions it leads to are listed in § 8 and each keeps its own convening.                                                                                                   |
| **Decides**           | D1 direction · D2 rigor inside the signed decision · D3 RL scope · D4 audience order · D5 one contract door for new evidence fields                                                                                                                                                                 |
| **Supersedes**        | Nothing. It sets priority inside [plan 112](./112-PP-PLAN-eval-platform-evolution-smevals-parity-and-superiority-2026-08-01.md) (§ 6) and leaves every binding listed in § 7 in force.                                                                                                              |
| **Inputs**            | [079](./079-RR-LAND-competitive-landscape-agent-eval-2026-06-17.md) landscape · a 2026-12-11 survey of evaluation, RL and testing leaders (sources in § 10) · a read of all six platform repositories on `origin/main`                                                                              |
| **Platform strategy** | Umbrella document `003-PP-PLAN-platform-strategy-trust-layer-and-rigor.md`, filed in [intent-eval-platform#60](https://github.com/intent-solutions-io/intent-eval-platform/pull/60); program issue [intent-eval-platform#61](https://github.com/intent-solutions-io/intent-eval-platform/issues/61) |
| **Beads**             | `bd_000-projects-nyfw2.1.1`; parent `bd_000-projects-nyfw2.1`; program `bd_000-projects-nyfw2`                                                                                                                                                                                                      |

## 1. Decision

The Intent Eval Platform becomes the **harness-neutral layer that turns an evaluation run into
signed, statistically sound, policy-gated evidence**. It accepts results from J-Rig and, after the
readiness decision, from other harnesses. It signs them, checks whether the evidence is adequate,
and decides ship, no-ship or advisory.

J-Rig stays the reference harness. It leads on the hard parts: repeated trials with intervals,
judges validated against human labels, and held-out test cases. It does not compete feature for
feature with first-party evaluation runners.

## 2. What changed

Doc 079 § 4 already named the wedge: the platform is "the notary, not the judge", and it turns
"any score (its own or, via Evidence Bundle ingestion, anyone else's)" into an auditable verdict.
Two things have changed since then.

1. **Running evaluations is becoming a commodity.** Claude Code now ships `claude plugin eval`.
   It is first-party and free, and it covers much of J-Rig's surface: a no-plugin baseline arm,
   three runs per case by default, LLM graders, isolated sessions, hidden case definitions,
   committed MCP replay recordings and CI exit codes. SkillsBench, built on the Harbor task
   format, evaluates skills with three arms (no skill, curated skill, self-generated skill).
   Neither signs its results, gates a release on a declared policy, or reports confidence
   intervals.
2. **Our own rigor sits beside the signed decision, not inside it.** The signed `j-rig eval` path
   runs each case once at temperature 0; `--samples` repeats only the judge. Wilson intervals and
   balanced sampling exist in the generic suite substrate (plan 112 Phase 3) but do not reach the
   signed skill row. The with-and-without-skill baseline is opt-in, compares two arms per
   criterion as yes or no, and the gate accepts `not-run`. The gate's decision logic reads no
   interval, pass-at-every-trial rate or minimum detectable effect. Judge replay against human
   labels exists but is unsigned and not wired to the gate.

A signed verdict on under-sampled evidence is a precise record of a weak measurement. The notary
position only holds if the notary also certifies that the evidence it signs is adequate.

## 3. Decisions

### D1 — Direction: trust layer plus rigor

The platform competes on what the leaders surveyed do not do: signed, Rekor-anchored evaluation
evidence; declarative policy decisions over signed bundles with an advisory tier; gates that stop
agents weakening tests; and fail-closed coverage honesty. It adds statistical adequacy to that
list. It does not try to become the best general-purpose evaluation runner.

### D2 — Rigor goes inside the signed decision

The signed J-Rig path and the gate absorb, in this order:

- repeated execution trials, with per-criterion intervals, the rate at which a case passes on
  every one of k trials, and the minimum detectable effect;
- a numeric, paired baseline difference with intervals, which policy can require for promotion;
- judge cards: agreement with human-labelled gold sets from at least two annotators, signed and
  checked for staleness;
- task validity: a reference solution and an agent-free null run per case, and a held-out split
  the Skill Refiner never sees;
- pinned runs: resolved model identifiers rather than aliases, plus judge, harness and image pins.

The methods for the first four are separate lab documents (beads `nyfw2.1.2` to `nyfw2.1.4`).
They must land before any field reaches the contract (D5).

### D3 — RL scope: evaluation as reward, interoperability only

J-Rig graders become usable as reward functions: rollout exports carry a reward, a score and the
grader digest, and the refiner's reward path and the gate's scoring path must share one grader
digest. The platform does not train models, host training environments or run RL infrastructure.

### D4 — Audience order

Work is sequenced for four audiences in this order: our own skill releases, client delivery,
standards and research, then the open-source community. Dogfooding on our own releases is the
first proof for every pillar.

### D5 — One contract door

Every new evidence field from D2 and D3 enters through **one reviewed, additive Evidence contract
release** (working name "vNext"). It is designed in Core first, drafted against at least two
emitters per [DR-018](./018-AT-DECR-isedc-council-session-5-jrig-reconciliation-2026-05-21.md),
follows [DR-064](./064-AT-DECR-evidence-bundle-predicate-compatibility-policy-2026-06-12.md), and
goes to a Class 1 ISEDC review before its first production-Rekor signature. That signature is
where a predicate freezes under
[DR-085](./085-AT-DECR-isedc-kernel-onewaydoor-correction-2026-06-17.md) and
[DR-086](./086-AT-DECR-dr-082-erratum-skill-refiner-pass-v1-freeze-and-amend-2026-06-18.md).
No consumer work that depends on a new field starts until that release ships.

## 4. Alternatives rejected

| Alternative                                                   | Why rejected                                                                                                                                                                                                              |
| ------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Race to be the best harness**                               | A first-party runner now ships free inside the CLI our audience already uses. Matching it feature for feature spends a solo maintainer's bandwidth where we have no structural advantage, and it contradicts doc 079 § 4. |
| **Pursue harness parity and the trust layer equally**         | Splits the same bandwidth across two products. The parity half has no end state, because the first-party runner keeps moving.                                                                                             |
| **Keep the trust layer and leave rigor outside the decision** | Leaves the weakness in § 2 item 2 in place. A signature on a single temperature-0 trial is not a claim a reviewer can rely on.                                                                                            |
| **Build RL training environments**                            | A different product, with compute and operations costs out of proportion to the wedge. Blueprint A § 3.3 and § 3.5 already rule out that class of work.                                                                   |

## 5. Reconciliation with existing doctrine

| Doctrine                                                                                                    | What it says                                                                                                                          | How this decision fits                                                                                                                                                                                                 |
| ----------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Blueprint A](./011-AT-ARCH-ecosystem-master-blueprint.md) § 1.1 mission and wedge                          | Deterministic evaluation and rollout gates, narrowed to Claude Code skills and MCP ecosystems.                                        | **Unchanged.** Results from other harnesses are accepted when they evaluate the artifacts the wedge covers. Accepting them does not widen the mission to "evaluation for everyone".                                    |
| Blueprint A § 3.6 (not the union of adjacent categories)                                                    | Interoperate by emitting standard envelopes, not by replacing adjacent products.                                                      | **Consistent.** Ingest consumes other runners' outputs instead of rebuilding those runners. The platform does not become an evaluation framework or a CI runner.                                                       |
| Blueprint A § 3.8 (no skill-generation product)                                                             | Re-open only by ISEDC, if self-generated-skill lift exceeds +8pp on the kernel-pinned set or reaches internal acceptance-rate parity. | **Unchanged.** A self-generated-skill arm may be added as a measurement instrument for that trigger. A reading above +8pp triggers an ISEDC convening, not a build.                                                    |
| Blueprint A § 3.3, § 3.5 and principle 9                                                                    | No distributed compute; bounded execution; sandboxed runtimes.                                                                        | **Consistent.** Containerized, pinned execution implements principle 9. It is not a compute platform.                                                                                                                  |
| Blueprint A principle 1 (deterministic spine)                                                               | Non-determinism allowed at the leaf, never in decision aggregation, exit codes or signing.                                            | **Consistent.** Trials are non-deterministic leaves. Statistics are computed deterministically from the recorded trials, and the decision stays a fail-closed policy over them.                                        |
| Blueprint A principles 3 and 5; plan 112 § 3.2                                                              | Evidence is append-only; regrading never mutates a raw run.                                                                           | **Consistent.** Regrading and corrections emit new bundles that name their source.                                                                                                                                     |
| [DR-010](./010-AT-DECR-isedc-council-session-4-widened-scope-2026-05-13.md) Q3 unification thesis           | Every validator emits Evidence Bundle rows.                                                                                           | **Extended, not changed.** An ingested external result enters as an Evidence Bundle row that records its provenance: run by us, or reported by someone else.                                                           |
| Doc 079 § 4 and § 6 (notary, not judge)                                                                     | The platform is the system of record for ship decisions, not the best scorer.                                                         | **Adopted.** This record makes that lane operational and adds one condition: the notary certifies the adequacy of what it signs.                                                                                       |
| [DR-109](./109-AT-DECR-isedc-governed-judgment-layer-2026-07-12.md) Q1 (plane above harnesses)              | The governance plane composes external harness SDKs and builds no in-tree harness.                                                    | **Same posture, applied to evaluation.** The platform does not race harness vendors. J-Rig is the existing reference emitter, kept, not a new runtime product. DR-109's own scope (the governance plane) is untouched. |
| [DR-103](./103-AT-DECR-isedc-skill-scoring-kernel-contracts-2026-06-25.md) C3 and B6.1–B6.4                 | No rolled score across heterogeneous dimensions; enforced structurally; renderers do no arithmetic.                                   | **Compliant; see § 5.1.**                                                                                                                                                                                              |
| DR-064, DR-085, DR-086 (one-way doors)                                                                      | Additive compatibility rules; a predicate freezes at its first production-Rekor signature.                                            | **Honoured by D5.**                                                                                                                                                                                                    |
| [DR-028](./028-AT-DECR-isedc-council-session-7-skill-refiner-plan-ratification-2026-05-27.md) Skill Refiner | The refiner makes evals-gated edits to human-curated skills.                                                                          | **Strengthened.** The held-out split keeps the gate's cases out of the refiner's reach, so an accepted edit cannot be memorization of the gate.                                                                        |

### 5.1 Intervals are not a C3 aggregate

C3 forbids a single score rolled up across different dimensions. A confidence interval on one
criterion's pass rate, computed from repeated trials of that criterion in one cell (one skill
version, configuration and model), describes a single homogeneous population. Plan 112 § 7.2
already allows pass rates and standard errors for homogeneous populations. The following stay
forbidden:

- an interval, mean or pass-at-every-trial rate pooled across criteria;
- any skill-level interval, "overall" rate or headline statistic;
- a renderer that computes an interval or a rate. Statistics are computed inside the verified
  bundle and rendered as emitted (B6.4);
- any field shape that would make a cross-criterion scalar representable (B6.1).

The statistical-evidence method (`nyfw2.1.2`) must state these rules normatively, and every
surface that emits or renders the new statistics must carry a test that proves them.

## 6. Relationship to plan 112

[Plan 112](./112-PP-PLAN-eval-platform-evolution-smevals-parity-and-superiority-2026-08-01.md)
stays the coordination authority for the run, grade, sampling and report substrate. This record
sets priority inside it:

- Substrate primitives that feed signed evidence come first: balanced execution sampling,
  regrading with lineage, and uncertainty metrics, carried through to the signed row and the gate.
- Report surfaces that do not feed a decision (live serving, broader static publication) come
  after D2.
- "Parity" in plan 112 means adopting the useful primitives. It is not a goal of matching any
  runner's product surface.
- Plan 112 § 7.1's split between execution sampling and judge sampling is an input to the
  statistical-evidence method, which must keep that split.

## 7. What is not changing

- No aggregate pass rate, leaderboard or headline statistic (C3 and DR-103 B6).
- No skill-generation product (Blueprint A § 3.8).
- No model training and no RL infrastructure.
- No in-tree general-purpose agent runtime.
- No new evidence field before the reviewed contract release (D5). `human-review/v1` stays
  staging-only (DR-103), and the dashboard does not self-attest without a second verifier
  ([DR-035](./035-AT-DECR-isedc-council-session-8-labs-dashboard-2026-05-29.md)).
- No ingest of external harness results, and no other external-framework expansion, until the
  platform's internal readiness decision passes. The readiness program is tracked in the umbrella.
- Held decisions stay with the acting head of board. This record does not decide or influence
  [DR-124](./124-AT-DECR-phase-a0-evidence-correction-2026-10-19.md) or
  [125](./125-DR-RFC-yaml-substitution-policy-disposition-2026-11-12.md).
- The partner-consent rule is unchanged.

## 8. Class 1 decisions this direction leads to

Each of these is a separate convening. None is decided here.

| Future decision                                                                  | Likely Class 1 trigger (Blueprint A § 2.3)                |
| -------------------------------------------------------------------------------- | --------------------------------------------------------- |
| Fields added to `gate-result/v1` or a new predicate by the contract release (D5) | Predicate URI subtype reservation; envelope schema change |
| Signing the gate's own decision row, if it needs a new signing identity          | New Fulcio identity issuance                              |
| Two-party control over changes to the trust root                                 | Signing key custody change                                |
| A proposal to a standards body for a signed evaluation-result predicate          | Standards-body submission                                 |
| Re-opening the § 3.8 anti-goal if the self-generated-skill arm reads above +8pp  | Blueprint A § 3.8 re-open                                 |

## 9. Revisit triggers

Reconvene on this direction if any of these happen:

- a widely used harness ships signed, policy-gated results with intervals, which would erase the
  differentiator in D1;
- the readiness decision fails in a way that makes D2 unreachable within two quarters;
- the self-generated-skill re-open condition in § 8 is met.

The landscape is refreshed every quarter (bead `nyfw2.1.5`, deferred) and this record is reviewed
at each refresh.

## 10. Sources

Accessed 2026-12-11.

- Claude Code plugin evaluation documentation: <https://code.claude.com/docs/en/plugin-evals>
- SkillsBench: <https://arxiv.org/abs/2602.12670>
- BenchFlow: <https://github.com/benchflow-ai/benchflow>
- Nonrepudiable evaluation results (argues that signing binds artifacts to builds but not a
  numeric result to the computation behind it): <https://arxiv.org/abs/2605.08586>

The full survey of evaluation, RL and testing leaders is kept privately. Its public summary,
including the gap-to-pillar traceability table, is the umbrella strategy document named in the
header.
