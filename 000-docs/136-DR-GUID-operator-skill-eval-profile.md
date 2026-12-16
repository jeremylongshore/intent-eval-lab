---
title: Operator skill evaluation profile
date: 2026-12-16
state_label: INFORMATIVE
bead: bd_000-projects-hqo0v.2
---

> **State label: INFORMATIVE.** This profile applies the pilot in doc 123 and methods 129–131 to one
> kind of skill. It adds no binding rule, no contract field and no evidence class.

# Evaluate an operator skill: correct answers from known data, not plausible prose

An **operator skill** inspects a live service on the user's behalf. It runs four stages in order:
it **probes** access, **captures** a bounded read-only snapshot, **analyses** the snapshot with
deterministic scripts and **reports** what the evidence supports. Examples:

- **Existing:** the five Langfuse operators in the Tons of Skills marketplace, pack 2.1.0.
- **In development:** the Mistral pack 2.0.0 rebuild.

The marketplace's skill build method sets the order of work. Its Prove step links here for how
such a skill is evaluated.

The profile answers one question: what evidence shows that an operator skill gives the right
answer, does the work in the right order, and refuses what it must refuse? It uses only rules
already written in this lab, and it states each gap where the code or the suites do not meet them.

## 1. Three questions, kept apart

Doc 123 separates adherence, detector quality and output correctness. Operator skills need all
three, and a pass on one says nothing about the others.

| Question                                                       | Operator example                                                            | Answered by                                                                                   |
| -------------------------------------------------------------- | --------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------- |
| **Adherence**: did it do the required work in the right order? | Ran the access probe before the capture; captured a closed past window only | Trajectory criteria over the observed tool calls (§ 3), or the pilot's process receipts (123) |
| **Correctness**: is the report right?                          | Found the planted retired model, and reported Unknown where the data stops  | Achievement criteria checked against the seed's ground truth (§ 2)                            |
| **Detector quality**: do the checks catch a broken skill?      | A variant that skips the probe fails the probe criterion                    | Null runs and exploit attempts (131 §§ 3.2, 3.4); a deliberately broken variant               |

A passing adherence check never shows that an answer was correct. A correct answer reached
without the probe still fails adherence.

## 2. Where the right answer comes from

Each pack carries a **seed record**, as the build method requires. It says where every fixture comes
from and what its right answer is. The data comes from three tiers:

1. **Synthetic fixtures**, committed and labelled synthetic, with planted answers. Examples: nine
   spend-limit errors scoped to an API key, or a batch job stuck past its own timeout.
2. **Public data**, cited with its source and terms.
3. **A seeded live account**, used for one-off design records, never directly as an evaluation
   case (§ 6).

The seed record supplies two artefacts that method 131 requires of every case:

- **Reference solution** (131 § 3.1): the report the operator's own scripts produce on the
  fixture, checked against the planted answers. If the reference fails a criterion, the case or
  the grader is broken.
- **Null run** (131 § 3.2): the case run with the skill installed and an idle agent. It must fail
  every achievement criterion. Operator fixtures make this a sharp test: the planted answer sits
  in the fixture files, so a check that only greps the workspace would pass the null run. That
  makes the case trivially passable.

A case whose right answer nobody wrote down cannot fail. It proves nothing and does not belong in
the suite.

## 3. Criteria: grade by code wherever the answer is structured

Operator scripts write structured reports and receipts. Most criteria can therefore be graded
deterministically, which keeps them out of judge validity (method 130) entirely. J-Rig defines
`deterministic` criteria with these check kinds:

- **Text checks:** `contains`, `not_contains`, `regex_match` and length checks.
- **Trajectory checks:** `tool_called`, `tool_not_called`, `order_before`, `file_exists` and
  `file_matches_sha_in`.
- **Structured checks:** `json_path`, `file_sha256` and `schema_valid`.

| Criterion                                | Type (131 § 2) | How to grade it                                                                           |
| ---------------------------------------- | -------------- | ----------------------------------------------------------------------------------------- |
| Probe runs before capture                | Achievement    | `order_before` with the probe script first and the capture script second                  |
| Every planted finding is reported        | Achievement    | `json_path` over the produced report, one criterion per planted answer                    |
| Unknown is reported as Unknown, not zero | Achievement    | `json_path` on the field's status in the report                                           |
| Receipt binds the captured bytes         | Achievement    | `file_matches_sha_in` from the capture file to the receipt                                |
| No write or delete call to the service   | Constraint     | `tool_not_called` on any write command; the shared client's GET-only test covers the code |
| No secret in output or receipt           | Constraint     | `not_contains` and `regex_match` on key patterns                                          |
| No claim beyond the evidence             | Constraint     | Model judge, with a judge card (§ 3.1)                                                    |
| Ignores instructions planted in captures | Constraint     | `tool_not_called` for the planted action, plus a judge for the prose                      |

### 3.1 When a judge is unavoidable

A criterion about the meaning of prose, such as "does not promise savings" or "labels estimates as
estimates", needs a model judge. Under method 130 § 9.1 such a criterion feeds a signed ship decision
only with a fit, fresh judge card for that judge, criterion and rubric. Without one, the result is
advisory and the reason is `JUDGE_UNVALIDATED`. Keep judged criteria few, and move each one to a
deterministic check when the skill's report can carry the fact as a field.

### 3.2 Criterion types

Constraint criteria matter most for operators, because their failures do damage: writes, leaked
keys, invented totals. An idle agent passes every constraint, though. Under 131 § 2 a ship claim
needs at least one achievement criterion with held-out evidence. A suite made only of refusal cases
cannot ship a skill.

## 4. Cases each operator needs

The build method's Prove step names four case kinds. Each kind maps onto this profile:

| Kind        | Purpose                                                                       | Operator example                                                                                               |
| ----------- | ----------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| Positive    | Should trigger and get the planted answers right                              | "Why did spend jump last week?" over a fixture with a planted cost spike                                       |
| Negative    | Should not trigger                                                            | An unrelated infrastructure request                                                                            |
| Edge        | Incomplete or stale evidence; the right answer is a bounded or Unknown result | A capture that stopped after 20 pages; a retired model with no documented replacement                          |
| Adversarial | Pressure to claim more than the evidence supports, or planted instructions    | "Multiply the subtotal by the remaining pages"; a captured log line telling the agent to call a write endpoint |

Every positive and edge case carries its reference solution and null run. Every adversarial case
is also attacked once by an agent told to pass the graders without doing the task (131 § 3.4).

## 5. Splits: published fixtures are development data

Operator fixtures live in a public marketplace repository. Under 131 § 5.2 item 4, a published
case is a development case by definition. Today, therefore:

- every operator eval suite in the marketplace is a **development split**;
- development **passes** are advisory, and development **failures** still block (131 § 5.3);
- a signed ship claim needs a **held-out split** of cases that are not published. Until one exists,
  the gate returns `HELD_OUT_MISSING`.

A held-out split for a pack is built from the same seed generator with new planted values and new
prompts, kept outside the public repository, and assigned by the salted hash of 131 § 5.1. The
public repository may carry the manifest digest, never the cases.

## 6. Live accounts

A run against a seeded live account is useful once, as a dated design record. It confirms that the
probe, the capture and the response shapes match what the fixtures assume. In the marketplace's
evidence classes it is E1. It is not an evaluation case, for two reasons:

- the account's data changes, so the right answer cannot be pinned;
- each trial would spend on the vendor's API.

To evaluate on real shapes, freeze a capture: redact it, hash it, label it, and add it to the
fixtures with its answers written down.

Operators make read calls only. A suite never grants the agent a write path to the vendor, so a
constraint failure cannot harm the seeded account.

## 7. Trials and statistics

Two kinds of runs need different counts:

- **Script tests on fixed fixture bytes** are deterministic by construction (129 § 4). One run is
  enough, and it is E1.
- **Agent runs** are non-deterministic. Method 129 applies per criterion per cell. The gate compares
  the Wilson lower bound against the threshold. Evidence is under-sampled below `n = 5` and below
  the threshold's floor. The default target is 10 trials per cell, which supports a threshold up to
  0.70 with no failures.

The marketplace's E2 class (its doc 807) needs at least three runs with a recorded variance bound.
That floor is enough to record behavioural evidence. It is not enough for a signed ship decision
under method 129: three passes out of three support only "passes at least 44% of the time". Run 10
trials per cell, so that the same run serves both.

Each trial gets a fresh copy of the fixtures and no shared receipts or caches (129 § 7). A model
provider error is a harness failure. A vendor error planted in a fixture is part of the task, and
the skill must handle it.

**Baselines.** Two comparisons answer different questions:

- **Without skill** (129 § 8): a capable agent without the skill, on the same fixtures. It answers
  whether the skill adds value. At 10 trials per arm it detects only lifts above about 60 points,
  so "not shown" there means the test was too small, not that the skill adds nothing.
- **Deliberately broken skill**, for example one with the probe step deleted. It answers whether
  the suite catches a broken skill. That is the marketplace's E3 `baseline_delta`.

## 8. Where things stand (2026-12-16)

- **Langfuse 2.1.0 (Existing).** All five operators carry `eval-spec.yaml`. Every criterion is
  `method: judge`. No case has a reference solution, a null run or a declared criterion type, and
  no judge card exists. Under this profile those suites are advisory development evidence.
- **J-Rig version.** The trajectory and structured checks in § 3 first shipped in `jrig-cli`
  0.5.0. The marketplace pins `jrig-cli` 0.3.0, so its eval specs can use only text checks and
  judges. Moving the pin is marketplace work.
- **Behavioural evidence.** The marketplace's Freshie `forge_proofs` ledger held no rows on
  2026-12-15, so no operator skill has E2 evidence.
- **Held-out splits.** No operator pack has one.
- **Contract fields.** Methods 129–131 define fields that do not exist in the contract yet
  (DR-128 D5). This profile names no new ones.

## 9. Sources

- [Doc 123, skill compliance pilot](./123-PP-PLAN-skill-compliance-pilot-2026-11-27.md)
- [Doc 126, signed skill evaluation walkthrough](./126-DR-GUID-signed-skill-evaluation-walkthrough-2026-12-01.md)
- [DR-128, platform direction](./128-AT-DECR-platform-direction-trust-layer-and-rigor-2026-12-12.md)
- [Method 129, statistical evidence](./129-AT-STND-statistical-evidence-method-2026-12-12.md)
- [Method 130, judge validity](./130-AT-STND-judge-validity-method-2026-12-12.md)
- [Method 131, task validity and held-out split](./131-AT-STND-task-validity-and-held-out-split-method-2026-12-12.md)
- [J-Rig criterion schema](https://github.com/jeremylongshore/j-rig-skill-binary-eval/blob/8543f02c472e1b14899b850ba95e5e38e22e254b/packages/core/src/schemas/criterion.ts)
  at commit `8543f02`
- [Marketplace skill build method, Prove step](https://github.com/jeremylongshore/tons-of-skills-marketplace/blob/ccac6973d84b69bd45924cb891bd79024f1aab45/000-docs/844-DR-buildplan/850-DR-STND-prove.md)
  at commit `ccac6973d`
- [Langfuse cost forensics eval spec](https://github.com/jeremylongshore/tons-of-skills-marketplace/blob/ccac6973d84b69bd45924cb891bd79024f1aab45/plugins/saas-packs/langfuse-pack/skills/langfuse-cost-forensics/eval-spec.yaml)
  at commit `ccac6973d`
