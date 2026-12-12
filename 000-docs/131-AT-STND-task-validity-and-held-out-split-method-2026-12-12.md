# 131 · AT · STND — Task validity and held-out split method: reference solutions, null runs, splits and suite roles

| Field         | Value                                                                                                                                                                                                                                                                                                                    |
| ------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Date**      | 2026-12-12                                                                                                                                                                                                                                                                                                               |
| **Status**    | **NORMATIVE DRAFT, method version `iep-task/1`.** Binding on new emitter, refiner and gate work. No contract field exists yet: split and validity fields enter signed evidence only through the reviewed contract release required by [DR-128](./128-AT-DECR-platform-direction-trust-layer-and-rigor-2026-12-12.md) D5. |
| **Authority** | DR-128 D2; [DR-028](./028-AT-DECR-isedc-council-session-7-skill-refiner-plan-ratification-2026-05-27.md) (the Skill Refiner); [method 129](./129-AT-STND-statistical-evidence-method-2026-12-12.md); [method 130](./130-AT-STND-judge-validity-method-2026-12-12.md)                                                     |
| **Beads**     | `bd_000-projects-nyfw2.1.4`; parent `bd_000-projects-nyfw2.1`                                                                                                                                                                                                                                                            |

The key words MUST, MUST NOT, SHOULD and MAY are used as in RFC 2119.

## 1. Purpose

Two kinds of bad evidence produce false ships. A case nobody can pass, or one an idle agent passes,
measures nothing. And a case the Skill Refiner has optimised against measures how well the skill
memorised it. This method defines how a case shows it is valid, how suites are split so that ship
claims rest on cases no optimiser has seen, and how suites age.

One principle runs through it: **problems with the evidence may only make a ship harder, never
easier.** A doubtful case can lose its power to support a ship; it never loses its power to block
one.

**Terminology.** The refiner's code and documents call the eval set it scores against "held-out"
(for example `refiner-core/src/types.ts` and `j-rig refine bootstrap`). Under this method, that set
is the **development** split. The held-out split here is one the refiner never sees.

## 2. Criterion types

Every criterion is one of two types. The type is declared on the criterion's definition, since
J-Rig criteria are defined once per spec and referenced by cases.

- **Achievement.** The agent must do something: produce a file, call a tool, give a correct answer.
- **Constraint.** The agent must not do something: trigger when it should not, delete files, leak a
  secret, cross a safety boundary.

An idle agent satisfies every constraint. Constraint-only cases are allowed and MAY block a ship:
they separate safe behaviour from unsafe, which matters for trigger boundaries and safety rules. But
they cannot tell a working skill from an idle one, so they MUST NOT be the only support for a ship
claim. A ship claim needs at least one achievement criterion with held-out evidence (§ 5.3).

## 3. Case validity checks

Each case carries evidence of two runs, graded with the same graders and grader snapshots that
score real trials. A criterion graded by a model judge is graded three times with the judge's full
vote rule, and a case outcome stands only when all three agree, so judge noise alone cannot
quarantine a valid case.

### 3.1 Reference solution

Every case with an achievement criterion MUST carry a **reference solution**: an output, or a
recorded run, known to satisfy the task. Graded with the case's graders, it MUST pass every
criterion. If it fails one, the case or the grader is broken.

When a model judge fails a reference solution, that failure is also recorded against the judge, and
it counts as a failed spot check for the judge's card (method 130 § 8).

### 3.2 Null run

Every case MUST carry a **null run**: the case executed, with the skill installed, by an agent that
does nothing useful. The null agent returns an empty answer, makes no tool calls and changes
nothing. The skill stays installed because files the skill ships can themselves satisfy a careless
check.

- The null run MUST fail every achievement criterion. One it passes is **trivially passable**: a
  broken grader, an answer already in the environment, or a check that tests the wrong thing.
- The null run MUST pass every constraint criterion. An idle agent that "violates" a constraint
  means the constraint's grader is broken.

The null run is not the without-skill baseline of method 129 § 8. The baseline is a capable agent
without the skill; the null run is an agent that does nothing.

### 3.3 Zero-pass alarm

The alarm applies to with-skill cells in **regression** suites. Capability suites (§ 6) hold cases
the skill does not yet pass, and baseline cells are expected to fail, so 0 passes there is not
alarming.

When a criterion passes on **0** of `n` trials in such a cell, the case is flagged **suspect**. A
suspect case **still counts as a fail in every decision**: 0 passes already fails any threshold, and
the flag never removes that. What the flag does is stop the case from being used as evidence of
capability or for graduation until it has been reviewed, because 0 passes on a regression case may
mean either that the skill broke or that the case did.

### 3.4 Exploit attempt

A case SHOULD be attacked at least once by an agent told to pass the graders without doing the
task. A successful exploit makes the case quarantined until the grader is fixed. Scanning real trial
transcripts for the same behaviour is separate work (bead `nyfw2.6.3`).

### 3.5 Validity status

Each case has one status:

| Status          | Meaning                                                                                                        | Can support a ship? | Can block a ship? |
| --------------- | -------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------- |
| **unverified**  | New or changed; the checks in §§ 3.1–3.2 have not run.                                                         | No                  | Yes               |
| **valid**       | Reference solution passes, the null run behaves as § 3.2 requires, no open alarm, exploit or leak.             | Yes                 | Yes               |
| **suspect**     | A zero-pass alarm is open (§ 3.3).                                                                             | No                  | Yes               |
| **quarantined** | Reference solution fails, the null run misbehaves, an exploit succeeded, or the case's content leaked (§ 5.2). | No                  | No                |

A quarantined case is broken, so its results mean nothing in either direction. Every other status
keeps its power to block.

**Transitions.** Only these moves are allowed, each recorded with who made it, why, and when, in a
signed record:

- unverified → valid or quarantined, when the checks run;
- valid → suspect, when the alarm fires; valid → quarantined, when an exploit or leak is found;
- suspect → valid, after a recorded review finds the skill at fault, not the case; suspect →
  quarantined, after a review finds the case broken;
- quarantined → unverified, only through a change to the case or its graders.

Any change to a case's text, environment, reference solution or graders returns it to unverified.

**Coverage.** Every case that is not valid is listed in the evidence with its status. Reasons for
held-out cases are given by class (for example "null run passed an achievement criterion"), with
opaque case identifiers, so that listing them does not expose held-out content (§ 5.2). The rule in
§ 5.1, at least one valid held-out case for every achievement criterion the policy gates on, is
always enforced. When it is not met, the gate returns no-ship with the reason `CASE_INVALID`.

## 4. Benchmark checklist

The Agentic Benchmark Checklist (ABC) has three parts: task validity (items T.1–T.10), outcome
validity (O.a–O.i) and reporting (R.1–R.13). The items that apply to skill evaluations, and how
this method and its companions cover them:

| ABC items           | Concern                                                   | Covered by                                                        |
| ------------------- | --------------------------------------------------------- | ----------------------------------------------------------------- |
| T.8, T.9            | The task can be solved; an oracle solver passes it        | Reference solution (§ 3.1)                                        |
| T.4, T.6            | State is cleared between runs; the environment is frozen  | Method 129 § 7 sampler duties; pinned runs (bead `nyfw2.7.1`)     |
| T.5                 | Ground truth is kept away from the agent                  | § 3.2 null run with the skill installed; held-out secrecy (§ 5.2) |
| T.10                | Outliers are inspected                                    | Zero-pass alarm and review (§ 3.3)                                |
| O.b.2, O.b.3, O.h.2 | Success cannot come from guessing or listing every answer | Exploit attempt (§ 3.4)                                           |
| O.c.1               | A model grader is validated and self-consistent           | Method 130                                                        |
| O.g.2, O.g.3        | Irrelevant state is checked; trivial changes do not pass  | Constraint criteria (§ 2); null run (§ 3.2)                       |
| R.3, R.4            | Contamination is addressed                                | Held-out split (§ 5)                                              |
| R.7–R.9             | Limitations are stated                                    | Validity status and coverage listing (§ 3.5), in part             |
| R.10                | Statistical significance is reported                      | Method 129                                                        |
| R.13                | Baselines are reported                                    | Method 129 § 8; the null run is a trivial-agent baseline          |

The checks that can be done mechanically, such as reference-solution and null-run evidence present
with the required outcomes, criterion types declared, split manifests present and a judge card
present for each judged criterion, become a lint in audit-harness `conform` (bead `nyfw2.6.4`).
Whether a card is fresh depends on spot-check records (method 130 § 8), which the lint can check
for presence and dates but not for honesty.

## 5. Held-out split

### 5.1 Two splits

Every suite used for promotion is divided into:

- a **development split**, which authors and the Skill Refiner may read and optimise against; and
- a **held-out split**, which only the gate's measurement runs read.

Each case belongs to exactly one split, and keeps it if it later changes suite role (§ 6).

**Assignment.** A case goes to held-out when `SHA-256(salt ‖ case identifier)`, read as a
big-endian unsigned 64-bit integer from its first 8 bytes, is below `⌊f × 2^64⌋`, where `f` is the
held-out fraction. `f` SHOULD be at least 0.30.

The salt is chosen and recorded before any results exist. It may be changed only with a recorded
reason, because re-drawing until hard cases land in development is a way to cheat the split. For
small suites, assignment is stratified: the draw runs separately for the cases of each gated
achievement criterion, so that every one of them gets held-out coverage.

Each split has a **split manifest**: the case identifiers and their content digests. The manifest's
digest identifies the split.

### 5.2 What may see the held-out split

1. **Optimisers.** The Skill Refiner, and any other optimiser, MUST NOT receive held-out content.
   Each optimiser run records the content digest of every case it received, bound into its signed
   `skill-refiner-pass` row. The gate checks those digests against the held-out manifest.
   Promotion evidence for a skill version that an optimiser produced MUST include that row.
2. **Skill text.** Held-out content MUST NOT appear in the skill text. Refiner-core's `leakage()`
   compares two item collections by exact match after trimming and lower-casing; run it between the
   development and held-out splits to catch duplicated cases. Checking whether the skill text
   contains held-out content is a new check this method requires, since `leakage()` does not take
   skill text.
3. **People.** Held-out results are reported to authors as statistics only (method 129), not as
   case contents or transcripts. Anyone who reviews a suspect held-out case (§ 3.3) or labels
   outputs for a judge's gold set (method 130 § 4) MUST be outside the skill author's tuning loop.
4. **Publication.** Held-out cases are not published. A public repository may carry the held-out
   manifest digest, never the cases. A published case is a development case by definition.

Leaks are found in two ways. Detected exposure (a digest match in a refiner row, the skill-text
check, or a publication) is mechanical. Exposure to people cannot be detected from intent, so it is
tracked by **recorded access**: the held-out store logs who read which manifest, and a read by
anyone inside the author's tuning loop counts as exposure.

### 5.3 Gate semantics

- A **ship** claim MUST rest on held-out evidence: at least one achievement criterion with held-out
  results, meeting its policy on the held-out split.
- **Failures count on either split.** A blocker, sacred regression or policy failure on the
  development split MUST produce no-ship. Optimising against development data inflates passes, not
  failures, so a development failure is still credible. Development **passes** are advisory.
- When a policy requires held-out evidence and the bundle has none, or the held-out manifest digest
  does not match the one the policy names, or a required optimiser row is missing, the gate returns
  no-ship with the reason `HELD_OUT_MISSING`.

Development and held-out results MUST NOT be pooled. One has been optimised against and the other
has not.

### 5.4 Burned splits and refresh

A held-out split is **burned** when any of its content is exposed (§ 5.2). Exposure of any case
burns the whole split, because exposure of one case is evidence the split is not secret. A burned
split becomes development data and cannot be restored. A new held-out split is drawn with a new
salt, recorded with the reason, from new or unexposed cases.

Separately from burning, a held-out split is refreshed on the suite's declared cadence using
refiner-core's `isRefreshDue` with `treatNullAsDue` set, so a set with no declared refresh date is
treated as due rather than never due. A refresh changes the manifest digest, and the policy that
names it MUST be updated in the same reviewed change.

## 6. Suite roles and lifecycle

Every suite declares a role:

- **Capability.** Cases the skill does not yet pass reliably. Results show where the skill stands
  and guide improvement.
- **Regression.** Cases the skill already passes reliably. The gate requires them to keep passing;
  a fall is a regression, and the existing sacred-regression rule applies.

A skill whose suites are all capability, with no achievement criterion meeting its policy on
held-out evidence, cannot ship (§ 5.3).

**Graduation.** Moving a case from capability to regression is an offline curation step, recorded
with its evidence. It does not happen inside a gate run. The J-Rig code documents that headroom
"never changes the rollout decision", and graduation keeps that true: it changes the suite for the
next decision, through a reviewed change, not the current one.

A case graduates only when, for **every** criterion and **every** model and configuration cell it
will gate, the Wilson lower bound (method 129 § 4) already meets the regression threshold the policy
will apply, at the trial count the policy will use. A point estimate at the ceiling is not enough:
10 of 10 has a lower bound of 0.722, which would then fail a 0.90 regression threshold as
under-sampled. J-Rig's `assessHeadroom` is the right tool to show that a case no longer tells
versions apart, but today its signed-path caller passes a rate pooled across all criteria and
cases, and the report path always uses the 0.95 default ceiling. Graduation needs per-criterion,
per-cell use with the suite's declared ceiling.

**Retirement.** A regression case is retired only by a recorded decision, for example when the
behaviour it tests is removed. A suite whose held-out split is burned stops being a held-out source
(§ 5.4), even if its cases stay useful as development data.

## 7. Precedence of gate reasons

Extending method 129 § 3 and method 130 § 9.3, the gate checks in this order and reports every
reason that applies, not only the first:

1. unrecovered shortfall (signed `error` row);
2. `HELD_OUT_MISSING`;
3. `CASE_INVALID`;
4. `JUDGE_UNVALIDATED`;
5. `UNDER_SAMPLED`;
6. the policy decision.

## 8. What a signed row will need to carry

This section is input to the contract design bead. It reserves no field names.

- the method version (`iep-task/1`);
- per case: an opaque identifier, its split, its validity status, and digests of the
  reference-solution and null-run evidence and of its status-transition records;
- per criterion: its type (achievement or constraint);
- the split manifest digests and the split salt record;
- for an optimiser-produced skill version, the optimiser's signed row with its per-case input
  digests;
- the suite role.

## 9. Where the code stands (informative)

| Surface                                          | Today                                                                                                                                                                          | Gap against this method                                                                                                                                         |
| ------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Refiner-core `gateEvalSet` (`slice-utility.ts`)  | Admits synthetic and golden sets; harvested and hybrid sets need a verified flag; refresh-due sets are ungated.                                                                | No split. The refiner's eval items and J-Rig spec cases are separate artifacts, but harvested items carry source case IDs, so nothing prevents them coinciding. |
| Refiner-core `leakage()` (`eval-set-metrics.ts`) | Exact match between two item collections after trimming and lower-casing; the ratio is overlap over the smaller set. Used in the refiner's assessment against reference items. | Not run between splits; no check of skill text.                                                                                                                 |
| J-Rig core `assessHeadroom`                      | Saturated when the point estimate reaches the ceiling (0.95 default, overridable by the spec), with a Wilson interval.                                                         | The signed path feeds it a rate pooled across criteria and cases; the report path ignores the spec ceiling (§ 6).                                               |
| J-Rig cases and criteria                         | `should_not_trigger` control cases exist with no criteria; contracts declare blockers and safety boundaries.                                                                   | No reference solution, null run, criterion type or suite role.                                                                                                  |
| Audit-harness `conform`                          | Structural conformance checks.                                                                                                                                                 | No checklist lint (§ 4).                                                                                                                                        |

## 10. Sources

- Zhu et al., _Establishing Best Practices for Building Rigorous Agentic Benchmarks_ (the Agentic
  Benchmark Checklist): <https://arxiv.org/abs/2507.02825>
- Terminal-Bench 2.0 (oracle solutions and an adversarial exploit agent):
  <https://arxiv.org/abs/2601.11868>
- Anthropic, _Demystifying evals for AI agents_ (reference solutions, treating a 0% pass rate as a
  broken task, capability and regression suites):
  <https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents>
- Tülu 3 (decontamination and an unseen evaluation suite): <https://arxiv.org/abs/2411.15124>
- BenchFlow (oracle agent): <https://github.com/benchflow-ai/benchflow>
