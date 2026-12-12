# 130 · AT · STND — Judge validity method: gold sets, human agreement, judge cards and staleness

| Field         | Value                                                                                                                                                                                                                                                                                                |
| ------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Date**      | 2026-12-12                                                                                                                                                                                                                                                                                           |
| **Status**    | **NORMATIVE DRAFT, method version `iep-judge/1`.** Binding on new emitter and gate work. No contract field exists yet: a judge card enters signed evidence only through the reviewed contract release required by [DR-128](./128-AT-DECR-platform-direction-trust-layer-and-rigor-2026-12-12.md) D5. |
| **Authority** | DR-128 D2 and D5; [DR-103](./103-AT-DECR-isedc-skill-scoring-kernel-contracts-2026-06-25.md) B3.2 and C3; [method 129](./129-AT-STND-statistical-evidence-method-2026-12-12.md) (`iep-stats/1`), which this method extends for model-judged criteria in § 9                                          |
| **Beads**     | `bd_000-projects-nyfw2.1.3`; parent `bd_000-projects-nyfw2.1`                                                                                                                                                                                                                                        |

The key words MUST, MUST NOT, SHOULD and MAY are used as in RFC 2119.

## 1. Purpose

J-Rig's behavioural layers rely on model judges. A signed verdict from a judge nobody has checked
against people records the judge's opinion with the authority of evidence. This method defines
what makes a judge fit to contribute to a signed decision, what a judge card records, how a gate
uses it, and when a card stops counting.

It covers model judges only. A deterministic check (a regex, a file test, a schema validation) is
validated by its own tests, not by this method.

## 2. Judge identity

A **judge** is the full configuration that produces a verdict:

- the provider and the resolved model identifier (never an alias);
- the rubric text for the criterion, the prompt template around it, and any few-shot examples in
  that template;
- what the judge is shown of the output under test, and how that output is serialized or
  truncated for it;
- decoding parameters: temperature, maximum tokens, any reasoning budget, seed and structured-output
  schema;
- the verdict parser, including how the model's answer maps to `pass`, `fail` and `unknown`;
- the retry and parse-failure policy;
- the number of votes per output and the rule that combines them;
- the J-Rig version that runs it.

The **judge identity digest** is SHA-256 over the RFC 8785 canonical JSON of all of these. It MUST
be part of the grader snapshot in the method 129 cell key, so a cell graded by a different judge is
a different cell. Changing any item makes a new judge, and the old judge's card does not transfer.

## 3. How a judge is asked

1. **One criterion per call.** Each judge call grades exactly one criterion. A prompt that grades
   several criteria at once MUST NOT feed signed evidence, because one criterion's reasoning leaks
   into another's verdict.
2. **Three answers.** The judge answers `pass`, `fail` or `unknown`. J-Rig's existing `yes`, `no`
   and `unsure` map onto these. A judge MUST be allowed to say it cannot tell.
3. **Unknown is not a pass.** When a trial's combined verdict for a criterion is `unknown`, the
   trial counts as `fail` for that criterion under method 129 § 2 rule 2, and the unknown is also
   counted on its own. An unsure judge cannot make a skill look better.
4. **The judge never sees the case's expected answer** beyond what the rubric states.

## 4. Gold sets

A **gold set** is a collection of outputs, each labelled `pass` or `fail` for one criterion by
people. It is the reference a judge is measured against.

### 4.1 Contents

- Items are real or captured outputs from the domain the criterion governs, not invented examples.
  Each item's bytes are pinned by digest, and the gold set has its own digest.
- Items are compared by normalized content (whitespace and line endings normalized), so a
  near-duplicate cannot appear twice.
- Each class (`pass` and `fail`) holds at least 40% of the items, so a judge cannot score well by
  always giving one answer.
- Gold labels are bound to the digest of the rubric text they were made under. If the rubric
  changes, the items MUST be relabelled.

### 4.2 Development and test items

Building a judge involves tuning its prompt, rubric wording and examples. Items used for that
tuning measure how well the judge fits them, not how well it judges. A gold set is therefore split:

- **development items**, which judge authors may read, tune against and use as few-shot examples;
- **test items**, which are used only to measure the judge for its card.

An item that has been seen during judge development, in any form, is a development item. A card
MUST be computed on test items only.

### 4.3 Minimum size

The **test** items MUST number at least **100 per criterion, with at least 40 in each class.**

The floor comes from the fitness limits in § 6. The probability that a judge is rated fit depends
on its true error rate (equal in both classes, no unknowns) and on the gold-set size:

| Gold items (pass / fail) | 2% item error | 5% item error | 8% item error | 10% item error |
| ------------------------ | ------------- | ------------- | ------------- | -------------- |
| 50 (30 / 20)             | 0.94          | 0.71          | 0.43          | 0.28           |
| 50 (25 / 25)             | 0.99          | 0.83          | 0.54          | 0.36           |
| 100 (60 / 40)            | 1.00          | 0.95          | 0.77          | 0.58           |
| 100 (50 / 50)            | 1.00          | 0.99          | 0.88          | 0.70           |

"Item error" is the probability that an item fails the all-three-runs rule of § 5, not the error
of a single run. If runs err independently, a 5% per-run error is about a 14% item error. At 50
items only a near-perfect judge reliably passes. At 100, a judge with 5% item error almost always
does.

### 4.4 Labelling

- At least **two annotators** label every item, independently and without seeing the judge's
  verdict or each other's labels.
- Annotators MUST be independent of the author of the skill under evaluation.
- Agreement is measured with **Krippendorff's α**, computed on the independent first-pass labels
  before any disagreement is settled, with a bootstrap 95% interval.
- **α ≥ 0.800 is required** for a gold set that supports a card, and the interval's lower bound
  SHOULD be at least 0.667. When 0.667 ≤ α < 0.800, the set may be used to improve the rubric but
  not to issue a card. Below 0.667, people do not agree on what the criterion means; the rubric
  MUST be revised and the items relabelled.
- Disagreements are settled by a third annotator or a recorded discussion. The settled label is the
  gold label, and the method of settlement is recorded.

**Tooling.** Potato 2.0 provides human labelling with Krippendorff's α, Cohen's κ and judge
alignment built in. It is licensed GPL-3.0, so it is used as an external tool and its code is not
vendored.

### 4.5 Provenance

Human labels cannot be reproduced the way a computation can. DR-103 B3.2 keeps `human-review/v1`
staging-only and names the trust criterion for human review: a verified reviewer identity and a
pinned session. Gold labels MUST meet that criterion. Annotators appear in the card by pseudonymous
identifier, because names in signed evidence create a privacy problem.

DR-128 D2 calls for signed judge cards. Under DR-128 D5, the field shape and whether a card can be
signed to production are decided by the contract review, not here. The statistics computed _from_
the labels are deterministic and recomputable either way.

## 5. Measuring a judge against its test items

Run the complete judge, including its vote rule, **three times** on every test item. The unit of
measurement is the item; the three runs are repeats of one item and MUST NOT be counted as separate
items (method 129 § 2 rule 1).

For each item:

- the item is **correct** only if all three runs return the gold label;
- the item is a **false pass** if any run returns `pass` on a gold-`fail` item, or if any run on a
  gold-`fail` item is missing or errored, so a judge that breaks on hard failures cannot hide them;
- the item is a **false fail** if any run returns `fail` or `unknown`, or is missing or errored, on
  a gold-`pass` item;
- the item is **unknown** if any run returns `unknown`.

The item's **judge label** is the gold label when the item is correct. Otherwise it is the wrong
answer the runs gave, taking `pass` first, then `unknown`, then `fail`.

Requiring all three runs to agree folds instability into accuracy: a judge that flips between runs
is wrong on that item. At temperature 0 repeats reveal little; they matter most for judges sampled
at higher temperature.

Then compute, with `n` the number of test items:

- **Confusion matrix** of item outcomes against gold labels.
- **Accuracy:** correct items divided by `n`, with its Wilson interval. Missing results and errors
  count as incorrect, so the denominator is every planned item.
- **False-pass rate:** false-pass items divided by gold-`fail` items, with its Wilson interval. Its
  upper bound is written `f_U`.
- **False-fail rate:** false-fail items divided by gold-`pass` items, with its Wilson interval.
- **Unknown rate.**
- **Cohen's κ** between the item judge labels and the gold labels, with `unknown` mapped to
  `fail`. κ is a
  diagnostic. Given the accuracy limit and the class balance, it adds no further constraint at
  these sizes, so it is not a fitness limit.

## 6. When a judge is fit

A judge is **fit** for a criterion when, on test items that meet § 4:

| Measure                                   | Requirement |
| ----------------------------------------- | ----------- |
| Gold-set Krippendorff's α (§ 4.4)         | ≥ 0.800     |
| Wilson lower bound of accuracy            | ≥ 0.80      |
| Wilson upper bound of the false-pass rate | ≤ 0.25      |

**What accuracy requires.** With 100 test items, at least 88 must be correct for the lower bound
to reach 0.80.

**What the false-pass limit allows.** With 40 gold-`fail` items:

| False passes | 0     | 1     | 2     | 3     | 4     | 5     |
| ------------ | ----- | ----- | ----- | ----- | ----- | ----- |
| `f_U`        | 0.088 | 0.129 | 0.165 | 0.199 | 0.231 | 0.261 |

Up to 4 false passes keep a judge fit. Fewer false passes still matter, because `f_U` feeds the
gate decision (§ 9.2).

**Exact comparison.** The card records `f_U` rounded **up** to 6 decimal places, as an exact
decimal. The fitness limits, and the gate's comparison in § 9.2, are evaluated with exact
arithmetic on that value, using method 129 § 5's algebraic test, so rounding cannot flip a result.

**Worked example.** On 100 test items (60 gold `pass`, 40 gold `fail`), a judge gets 54 of the
`pass` items and 38 of the `fail` items right on all three runs. Accuracy is 92 of 100, lower bound
0.850. It has 2 false passes, so `f_U` is 0.165. The judge is fit.

## 7. The judge card

A **judge card** describes **one judge and one criterion**. It carries:

- the method version (`iep-judge/1`);
- the judge identity digest and its parts (§ 2);
- the criterion identifier and the digest of its rubric text;
- the test-item digest, item count and count per class, and the development-item digest;
- the annotator count with pseudonymous identifiers, α with its interval, and the settlement method;
- the label provenance (§ 4.5);
- digests of the per-item gold labels and of every per-run judge verdict, so the confusion matrix
  can be rebuilt;
- the confusion matrix, accuracy, false-pass, false-fail and unknown rates with their Wilson
  intervals, and κ;
- the fitness result against § 6;
- the date it was measured;
- links to its spot-check records (§ 8).

A verifier rebuilds the confusion matrix from the pinned labels and verdicts, recomputes every
statistic and the fitness result, and rejects a card that does not match.

## 8. Staleness and spot checks

A judge card is **stale**, and is treated as missing, when any of these is true:

1. the judge identity has changed (§ 2), including any change to the resolved model;
2. the criterion's rubric text has changed;
3. the gold set has changed;
4. the card is more than **90 days** old;
5. its spot checks are overdue or have failed;
6. the judge has failed a confirmed reference solution (method 131 § 3.1).

**Spot checks.** While a card is in use, the judge's live verdicts for the criterion are labelled
by people under the § 4.4 protocol every 30 days. The sample is drawn by the judge's verdict, so
that rare classes are seen: at least **20** verdicts of `pass` and at least 10 of `fail` or
`unknown` each period, or all of them if there are fewer. The card goes stale when either:

- the Wilson lower bound of the spot-check false-pass rate exceeds the card's `f_U`; or
- the Wilson upper bound of accuracy on either gold class in the spot checks falls below 0.80.

These tests catch only clear degradation, because a single period holds few items. So spot checks
also accumulate. Once the spot checks since the card was measured hold at least 40 gold-`fail`
items, the gate uses the larger of the card's `f_U` and the Wilson upper bound of the cumulative
spot-check false-pass rate (§ 9.2).

Live outputs are not class-balanced, so spot checks are compared per class, not by overall
accuracy.

Staleness is evaluated when the evidence row is emitted and again when the gate decides. A stale
card can be renewed only by re-measuring on test items that meet § 4.

## 9. Gate semantics

### 9.1 A card is required

For every model-judged criterion that feeds a signed ship decision, the gate MUST require a fit,
fresh card. The card MUST match the row: its judge identity digest equals the judge in the row's
grader snapshot, and its criterion identifier and rubric digest equal the row's. A card for a
different judge, criterion or rubric is treated as missing.

A missing, stale, unfit or mismatched card produces no-ship with the reason `JUDGE_UNVALIDATED`,
naming the criterion and the failed condition. A policy MAY run without cards, but its result is
advisory and cannot be a signed ship.

### 9.2 The threshold allows for judge error

A judge with false-pass rate `f` turns some real failures into passes, so the observed pass rate
can be as high as `p + (1 − p) × f`, where `p` is the true rate. For a model-judged criterion this
method therefore replaces method 129 § 5's comparison `L ≥ t` with:

`L_adj ≥ t`, where `L_adj = max(0, (L − f_U) / (1 − f_U))`

and `L` is the method 129 Wilson lower bound, `f_U` the false-pass upper bound in force (the card's,
or the larger cumulative spot-check bound of § 8). The clamp at 0 matters: without it, a skill with
no passes could have a negative `L_adj` whose even powers clear a small `pass^k` threshold.

`pass^k` thresholds use `L_adj^k` in place of `L^k`. The signed pass rate itself is reported
uncorrected, and `L_adj` is reported beside it. In exact form, the comparison is method 129 § 5's
algebraic test at the effective threshold `t_eff = t × (1 − f_U) + f_U`, computed exactly from the
recorded `f_U` (§ 6). For `pass^k ≥ t_k` the effective threshold is
`t_k^(1/k) × (1 − f_U) + f_U`.

**Confidence and its assumption.** The observed pass rate is at most `p + (1 − p) × f`, and false
fails only lower it. Each bound holds with nominal one-sided 97.5% confidence, so by the union bound
the adjusted comparison holds with at least nominal 95%, without assuming the two are independent.
This rests on one assumption: the skill's failing outputs fool the judge no more often than the gold
set's failing items did. An optimiser that tunes a skill against results graded by the same judge
can learn outputs that fool it, which breaks the assumption exactly where the risk is highest. So
for a skill version an optimiser produced, a person MUST check a sample of the judge's `pass`
verdicts on that version's held-out trials before a signed ship: at least 20, or all of them if
fewer. A single false pass found makes the card stale.

**Effect on trial floors.** A judged criterion's floor is method 129's floor at the effective
threshold:

| `f_U` | Threshold 0.60 | Threshold 0.70 | Threshold 0.80 |
| ----- | -------------- | -------------- | -------------- |
| 0.071 | 7              | 10             | 17             |
| 0.088 | 7              | 11             | 18             |
| 0.129 | 8              | 11             | 19             |
| 0.165 | 8              | 12             | 20             |
| 0.231 | 9              | 13             | 22             |

The `f_U` values are those of 0 false passes in 50 gold-`fail` items, then 0, 1, 2 and 4 in 40.

**Example.** A skill passes 27 of 30 trials on a judged criterion: `L` = 0.744. With the § 6
worked-example judge (`f_U` = 0.165), `L_adj` = 0.693, which misses a 0.70 threshold. With 29 of 30
(`L` = 0.833), `L_adj` = 0.8004, which meets 0.80 by the exact test.

**Baseline differences.** Differences between baseline arms (method 129 § 8) are not adjusted. The
sign of a difference survives judge error when both arms fool the judge equally often, but
skill-shaped outputs may fool it more than baseline outputs, so this is an assumption, not a
guarantee. Judge error also shrinks a true difference by the factor `1 − f − g`, where `f` and `g`
are the false-pass and false-fail rates, so the detectable effect grows by `1 / (1 − f − g)`. A
later method version may refine this.

### 9.3 Precedence

Checks apply in this order: unrecovered shortfall (method 129 § 3), then `JUDGE_UNVALIDATED`, then
`UNDER_SAMPLED`, then the decision. The highest-precedence reason sets the outcome class: an
unrecovered shortfall is a signed `error` row with no verdict, and any of the others is no-ship. The
gate lists every reason that applies, not only the one that set the outcome.

## 10. What stays forbidden (C3)

1. No judge quality score combined across criteria, and no "overall judge accuracy".
2. No count or share across criteria, such as "7 of 9 judges fit".
3. A judge card describes one judge and one criterion.
4. Renderers show judge-card statistics as emitted and compute none of their own (DR-103 B6.4).
5. Every surface that emits or renders judge cards carries a test proving rules 1 to 4.

## 11. Where the code stands (informative)

| Surface                                        | Today                                                                                                                                    | Gap against this method                                                                                                                                                                                                         |
| ---------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| J-Rig `core/src/judgment/calibration.ts`       | `runCalibration` measures accuracy against golden cases; `unsure` counts as a mismatch; an empty set reports accuracy 0, failing closed. | Pools accuracy across criteria, which § 10 forbids. No false-pass rate, interval, class balance, size floor or repeat rule.                                                                                                     |
| J-Rig `judge-replay` commands                  | Replays fixed outputs against human labels bound to exact corpus bytes; repeat disagreement is counted.                                  | Its planned denominator is rows × repeats, which § 5 forbids for a card. Unsigned; labels are caller-attested; no card; not read by the gate.                                                                                   |
| Refiner `refiner-core/src/eval-set-metrics.ts` | Brier score and expected calibration error over judge confidence.                                                                        | `calibration([])` reports Brier 0 and ECE 0, but its only consumer, the refiner's assessment, first refuses fewer than `minCalibrationSamples` (at least 1) predictions. No judge card, false-pass rate or per-criterion split. |
| Rollout gate                                   | Reads no judge evidence.                                                                                                                 | § 9.                                                                                                                                                                                                                            |

## 12. Sources

- Anthropic, _Demystifying evals for AI agents_ (calibrate model graders against people, give the
  judge an "Unknown" option, one judge per dimension):
  <https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents>
- Potato annotation tool (judge alignment, Krippendorff's α, Cohen's κ):
  <https://github.com/davidjurgens/potato>
- LangSmith Align Evals (calibrating a judge against expert labels):
  <https://docs.langchain.com/langsmith/improve-judge-evaluator-feedback>
- Krippendorff, _Content Analysis: An Introduction to Its Methodology_ (α thresholds of 0.667 and
  0.800).
- RFC 8785, _JSON Canonicalization Scheme_: <https://www.rfc-editor.org/rfc/rfc8785>

The fitness-probability table in § 4.3 comes from an independent review of an earlier draft; every
other number was computed with the Wilson formula of method 129 and checked by that review or
recomputed after it.
