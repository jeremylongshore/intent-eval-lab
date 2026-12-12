# 129 · AT · STND — Statistical evidence method: repeated trials, intervals, pass-all-k and minimum detectable effect

| Field         | Value                                                                                                                                                                                                                                                                                     |
| ------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Date**      | 2026-12-12                                                                                                                                                                                                                                                                                |
| **Status**    | **NORMATIVE DRAFT, method version `iep-stats/1`.** Binding on new emitter and gate work. No contract field exists yet: the fields in § 10 enter only through the reviewed contract release required by [DR-128](./128-AT-DECR-platform-direction-trust-layer-and-rigor-2026-12-12.md) D5. |
| **Authority** | DR-128 D2 and § 5.1; [DR-103](./103-AT-DECR-isedc-skill-scoring-kernel-contracts-2026-06-25.md) C3 and B6; [plan 112](./112-PP-PLAN-eval-platform-evolution-smevals-parity-and-superiority-2026-08-01.md) § 7 and Phase 8                                                                 |
| **Beads**     | `bd_000-projects-nyfw2.1.2`; parent `bd_000-projects-nyfw2.1`; blocks the contract design bead `bd_000-projects-nyfw2.2.1`                                                                                                                                                                |

The key words MUST, MUST NOT, SHOULD and MAY are used as in RFC 2119.

## 1. Purpose

One run of a non-deterministic agent cannot support a signed ship claim. This method defines the
statistics a signed decision carries, how they are computed, when evidence is too thin to decide,
and which summaries stay forbidden. It turns DR-128 D2 into rules an emitter, a verifier and the
rollout gate can each check.

## 2. Units

- **Trial.** One complete execution of a task under one configuration and one model, followed by
  grading. This is plan 112's _execution sample_.
- **Judge sample.** One repeated grading of a single captured output. This is plan 112's _judge
  sample_.
- **Cell.** One task identity and version, one configuration identity and version, one resolved
  model identifier, and one grader snapshot. This is the key `samplingCellKey` already uses, plus
  the grader snapshot.
- **Criterion.** One graded dimension of a task: one required check or one judge question.
- **Statistical unit.** Every statistic in this method describes **one criterion in one cell**.

Rules:

1. Judge samples MUST NOT be counted as trials. Repeating a judge on one output measures judge
   variance, not execution variance.
2. A trial's verdict for a criterion is `pass` or `fail`. A judge answer of `unknown` counts as
   `fail` for the decision, and is also counted separately so the judge's unknown rate stays
   visible. Leaving such trials out would fail open: if a judge is unsure more often on bad
   outputs, dropping those trials raises the pass rate.
3. A trial whose grade is missing because grading itself failed (a judge provider error, not a
   judge answer) is re-graded from its immutable raw run within the retry budget. It is never
   silently dropped.
4. `n` is the number of completed trials for the criterion in the cell, and `c` is how many of
   them passed. After rules 2 and 3, every completed trial is in `n`.

## 3. Infrastructure failures

A **harness failure** is a trial that did not run because of the infrastructure: a runner error,
a provider or transport failure, or a time-out caused by either. It is recorded in the ledger,
counted in `harness_failure_count`, and excluded from `n` (plan 112 § 7.1). The sampler tops the
cell up to the target.

An agent that exhausts its declared time or step budget on the task has **failed the task**. That
trial is completed and graded `fail` on every criterion it did not meet; it is not a harness
failure. Emitters MUST record which of the two caused a time-out, because the two are treated in
opposite ways.

Precedence, applied in this order for each cell:

1. **Unrecovered shortfall.** If harness failures or failed re-grading leave the cell short of its
   target after the declared retry budget, the failure is unrecovered. Plan 112 Phase 8 governs:
   no verdict, and a signed `error` row with a class-first reason. A partial cell MUST NOT be
   decided on the trials that happened to complete.
2. **Under-sampled.** Otherwise, if any criterion's `n` is below its floor (§ 6), the result is
   no-ship with `UNDER_SAMPLED`.
3. **Decide.** Otherwise the policy is applied (§ 5 to § 8).

## 4. Pass rate and its interval

For each statistical unit:

- **Point estimate:** `p̂ = c / n`.
- **Interval:** the two-sided 95% **Wilson score interval**, `[L, U]`.

The Wilson interval is REQUIRED. The normal-approximation (Wald) interval MUST NOT be used for a
decision: it under-covers at small `n` and collapses to zero width when `c = 0` or `c = n`. Normal
approximations are known to under-cover on datasets smaller than a few hundred items (Bowyer et
al. 2025), and gate cells are far smaller than that.

J-Rig's `wilsonInterval` in `packages/core/src/sampling/substrate.ts` already implements this
interval with `z = 1.959963984540054`. Every emitter and verifier MUST produce the same bounds to
within `1e-9`, clamped to `[0, 1]`.

**A zero standard error does not mean certainty.** A cell where every trial passed has a sample
variance of zero, but the agent is still non-deterministic. A dimension may be treated as
deterministic only when it is deterministic by construction: a deterministic check applied to
fixed input bytes. An agent execution never qualifies.

### 4.1 Worked example: what a few passes support

| Trials passed | All-pass Wilson lower bound `L` | Reading                                                          |
| ------------- | ------------------------------- | ---------------------------------------------------------------- |
| 3 of 3        | 0.439                           | Three clean runs support only "passes at least 44% of the time". |
| 5 of 5        | 0.566                           |                                                                  |
| 10 of 10      | 0.722                           |                                                                  |
| 20 of 20      | 0.839                           |                                                                  |
| 30 of 30      | 0.886                           |                                                                  |

| Result   | `p̂`   | 95% Wilson interval |
| -------- | ----- | ------------------- |
| 9 of 10  | 0.900 | [0.596, 0.982]      |
| 8 of 10  | 0.800 | [0.490, 0.943]      |
| 27 of 30 | 0.900 | [0.744, 0.965]      |
| 29 of 30 | 0.967 | [0.833, 0.994]      |

## 5. Decision semantics

A policy threshold on a pass rate, `t`, is met when **`L ≥ t`**. The gate MUST compare against the
lower bound, never against `p̂`. A policy validator MUST reject any threshold outside `0 < t < 1`:
`t ≤ 0` would ship a criterion that never passes, and `t ≥ 1` can never be met.

**Exact comparison.** Floating-point bounds can make an emitter and a verifier disagree when `L`
is within rounding of `t`. The decision MUST therefore use the equivalent algebraic test, which
needs no square root:

`L ≥ t` exactly when `c/n ≥ t` and `n × (c/n − t)² ≥ z² × t × (1 − t)`.

**What the confidence means.** Comparing the lower bound of a two-sided 95% interval is a one-sided
test at a nominal 97.5%. The Wilson interval is an approximation: in the cases checked while
writing this method, the worst-case chance of passing a criterion whose true rate is just below
`t` was about 3%, against the nominal 2.5%. This method accepts that in exchange for Wilson's good
small-sample behaviour. It does not claim a guaranteed bound; an exact (Clopper–Pearson) interval
would give one at the cost of more trials, and is a candidate for a later version.

Each criterion in each cell is checked on its own, and the ship decision is the AND of those
checks. The existing blocker and sacred-regression rules still apply first; a wide interval cannot
override a blocker.

The method adds no correction for testing several criteria at once, because the decision is an
AND: a false ship would need every criterion to pass falsely, so the false-ship rate is at most
that of a single test. Adding criteria makes a false no-ship more likely, which is the safe
direction. This reasoning holds only for AND. A policy that ships when **any** of several checks
passes (for example, "adds value on at least one criterion") MUST apply a Holm correction across
those checks.

## 6. Trial counts and under-sampled evidence

**Default.** The default target is **10 trials per cell**.

**Required `n` for a threshold.** A threshold cannot be met by fewer trials than the smallest `n`
for which even a perfect record clears it. That `n` is the floor for the threshold, and the target
MUST be at least that large:

| Threshold `t` | Smallest `n` that can pass with 0 failures | With up to 1 failure | With up to 2 failures |
| ------------- | ------------------------------------------ | -------------------- | --------------------- |
| 0.50          | 4                                          | 8                    | 11                    |
| 0.60          | 6                                          | 11                   | 14                    |
| 0.70          | 9                                          | 15                   | 21                    |
| 0.80          | 16                                         | 25                   | 33                    |
| 0.90          | 35                                         | 53                   | 69                    |

The zero-failure floor has a closed form: `n = ⌈z² × t / (1 − t)⌉`.

A policy author picks `t` and how many failures the suite should tolerate, then reads the target
from the table. A target of 10 fits a threshold of 0.70 or lower with zero failures. Thresholds of
0.80 or above need the larger counts shown.

**Floor for a `pass^k` threshold.** A threshold `t_k` on `pass^k` is met when `L^k ≥ t_k` (§ 7),
that is when `L ≥ t_k^(1/k)`. Its floor is the zero-failure floor for `t_k^(1/k)`, and it is never
below `k`:

| `pass^k` threshold | Needs `L ≥` | Floor `n` |
| ------------------ | ----------- | --------- |
| `pass^3` ≥ 0.50    | 0.794       | 15        |
| `pass^3` ≥ 0.70    | 0.888       | 31        |
| `pass^5` ≥ 0.80    | 0.956       | 85        |

The default of 10 trials cannot meet any of these. A policy that uses `pass^k` must raise its
target.

**Floor for a baseline requirement.** A policy that requires the skill to add value (§ 8.1) MUST
declare the smallest lift it cares about, `δ`. The baseline evidence is under-sampled when its
minimum detectable effect (§ 8.2) is larger than `δ`.

**Under-sampled.** Evidence for a criterion is **under-sampled** when any of these hold:

- `n < 5`;
- `n` is below the zero-failure floor for any pass-rate or `pass^k` threshold the policy applies to
  it, or below `k`;
- for a baseline requirement, the minimum detectable effect exceeds `δ`.

When a policy requires statistics and receives under-sampled evidence, the gate MUST NOT ship. It
returns no-ship with the reason `UNDER_SAMPLED`, naming the cell, the criterion, `n` and the floor.
Under-sampled is a property of the evidence, not of the skill, so the reason MUST be distinguishable
from a quality failure.

## 7. Pass-all-k (`pass^k`)

`pass@k` is the chance that **at least one** of `k` tries succeeds, estimated as
`1 − C(n − c, k) / C(n, k)` (Chen et al. 2021). It suits search-style tasks where one success is
enough. `pass^k` is the chance that **all** `k` tries succeed. It measures reliability, which is
what a release decision needs: a skill people run daily has to keep working, not succeed once in
`k`.

`pass^k` is computed per criterion. Under C3 it does not bound the chance that a run meets
**every** criterion `k` times in a row: three independent criteria each at 0.9 give 0.73 per run
and 0.39 over three runs. Readers must not take per-criterion `pass^k` values as a whole-run
reliability figure.

For each statistical unit, with `k` declared by the policy and `n ≥ k`:

- **Estimate:** `pass^k = C(c, k) / C(n, k)`, the unbiased estimator from τ-bench.
- **Conservative lower bound:** `L^k`, where `L` is the Wilson lower bound from § 4. If trials are
  independent with a common pass rate `p`, the true `pass^k` is `p^k`, and `L^k` is below it
  exactly when `L` is below `p`. So `L^k` carries the same one-sided nominal 97.5% as `L`.

When `n < k` the estimate is undefined and the evidence is under-sampled (§ 6).

A policy threshold on `pass^k` MUST be compared against `L^k`, not against the estimate.

**Independence is an assumption the sampler must earn.** Trials are only independent if nothing
carries over between them. The sampler MUST give each trial a fresh environment, share no state or
cache between trials, and run the configured sampling parameters. Shared state or provider drift
makes trials correlated, and correlated trials make every interval in this method too narrow.

**Worked example.** With 9 passes in 10 trials:

| `k` | `pass@k` | `pass^k` estimate | `L^k` (`L` = 0.596) |
| --- | -------- | ----------------- | ------------------- |
| 1   | 0.900    | 0.900             | 0.596               |
| 3   | 1.000    | 0.700             | 0.212               |
| 5   | 1.000    | 0.500             | 0.075               |

`pass@k` says the skill looks perfect from `k = 3` onward. `pass^k` says that three runs in a row
succeed only 70% of the time, and the evidence guarantees only about 21%. With 29 of 30, `L^3` is
0.579; with 20 of 20 it is 0.590.

## 8. Baseline difference and minimum detectable effect

### 8.1 Difference in a cell

The with-skill arm and the without-skill arm of a cell are run as independent samples. Their
difference is `Δ = p̂_with − p̂_without`, and its interval MUST be the **Newcombe hybrid score
interval** (Newcombe 1998, method 10). That interval is built from the two arms' Wilson intervals,
so it stays consistent with § 4.

The sampler MUST interleave the two arms (alternate them, or randomise their order) so that
provider drift during a run does not land on one arm. If the arms are instead matched trial by
trial, for example by a shared seed or instance, they are not independent and need a paired
interval. Paired designs are reserved for a later version.

The skill **adds value** on a criterion in a cell when the interval's lower bound is above zero.

| With skill | Without skill | `Δ`   | 95% Newcombe interval | Adds value? |
| ---------- | ------------- | ----- | --------------------- | ----------- |
| 10 of 10   | 6 of 10       | 0.400 | [0.038, 0.687]        | Yes, barely |
| 9 of 10    | 5 of 10       | 0.400 | [−0.002, 0.676]       | Not shown   |
| 9 of 10    | 7 of 10       | 0.200 | [−0.160, 0.514]       | Not shown   |
| 27 of 30   | 21 of 30      | 0.200 | [−0.005, 0.390]       | Not shown   |
| 85 of 100  | 70 of 100     | 0.150 | [0.034, 0.261]        | Yes         |

The same 0.40 difference is shown with 10 of 10 against 6 of 10, and not shown with 9 of 10 against
5 of 10. That is the point of carrying the interval: point differences alone would call both
results equal.

### 8.2 Minimum detectable effect

Every baseline comparison MUST report its **minimum detectable effect (MDE)**: the smallest true
difference the design would detect 80% of the time with the § 8.1 rule. With `n` trials per arm and
`p̄` the mean of the two arms' pass rates, the normal-approximation formula is:

`MDE ≈ (1.960 + 0.842) × √(2p̄(1 − p̄) / n)`

Using the mean rate makes the formula conservative. Its results match exact power for the
Newcombe rule to within a few points in the cases checked (for example 0.85 at 10 trials per arm,
0.82 at 30).

| Trials per arm | MDE at `p̄` = 0.5 | MDE at `p̄` = 0.7 |
| -------------- | ---------------- | ---------------- |
| 10             | 0.626            | 0.574            |
| 30             | 0.362            | 0.331            |
| 50             | 0.280            | 0.257            |
| 100            | 0.198            | 0.182            |
| 200            | 0.140            | 0.128            |

**Reading.** SkillsBench reports an average lift of 16.2 percentage points for curated skills.
Detecting a lift that size in one cell needs about 150 trials per arm at `p̄` = 0.5, and about 126
at `p̄` = 0.7. At the default of 10 trials, a cell only detects lifts above about 60 points.

So a baseline result of "not shown" at small `n` means the test could not see the lift. It does not
mean the skill adds nothing, and an emitter or renderer MUST NOT phrase it that way. The MDE is what
lets a reader tell the two apart.

### 8.3 Comparisons across tasks

Pooling one criterion's difference across many tasks gains power. It needs a paired analysis with
standard errors clustered by task, because trials of the same task are correlated (Miller 2024).
Such cross-task estimates MAY appear in unsigned reports under plan 112 § 7.2.

They MUST NOT enter signed evidence until the contract review required by DR-128 D5 has confirmed
that the shape is C3-compliant. They are a candidate for a later method version, not part of
`iep-stats/1`.

The same clustering applies wherever observations share a parent. When judge samples are summarized
per trial, the trial is the cluster.

## 9. What stays forbidden (C3)

These restate DR-103 C3 and B6 for statistics, and are normative here:

1. No interval, rate, `pass^k`, difference or MDE pooled across criteria.
2. No skill-level, suite-level or "overall" statistic, and no headline number.
3. Renderers do no arithmetic. Every statistic is computed by the emitter, carried inside the
   verified bundle, and rendered as emitted (B6.4).
4. No field shape that can hold a cross-criterion scalar (B6.1).
5. Every surface that emits or renders these statistics carries a test proving rules 1 to 4.

## 10. What a signed row will need to carry

This section is input to the contract design bead. It reserves no field names and creates no
schema.

Per statistical unit, a verifier needs enough to recompute every statistic without trusting the
emitter:

- the cell key and the criterion identity;
- the method version (`iep-stats/1`);
- `attempted`, `completed`, `harness_failure_count`, `ungraded` and `n`, `c`;
- the confidence level and the Wilson bounds;
- `k` and the `pass^k` estimate and bound, when a policy declares `k`;
- for a baseline, each arm's `n` and `c`, the difference, the Newcombe bounds and the MDE with the
  reference rate used;
- the policy threshold and the under-sampled determination.

Counts are the source of truth; statistics are derived from them. A verifier recomputes from the
counts, and a row whose emitted statistics do not match within `1e-9` MUST be rejected. That
recomputation belongs in audit-harness `report-lineage`, which already recomputes Wilson bounds
for reports.

## 11. Where the code stands (informative)

| Surface                                   | Today                                                                                                                                         | Gap against this method                                                                                                                   |
| ----------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- |
| J-Rig `core/src/sampling/substrate.ts`    | Balanced target-N planner; per-cell Wilson interval; harness failures kept apart from quality failures.                                       | Feeds reports only, not the signed skill row. Also emits a Wald `standard_error` that MUST NOT be used for a decision.                    |
| Signed `j-rig eval`                       | One trial per case at temperature 0; `--samples` repeats the judge only.                                                                      | No execution trials, so § 4 to § 8 cannot be computed.                                                                                    |
| J-Rig `core/src/governance/baseline.ts`   | With and without arms compared as yes or no per criterion.                                                                                    | No counts, no interval, no MDE (§ 8).                                                                                                     |
| Refiner `refiner-core/src/accept.ts`      | One-sided two-sample z-test, `α` = 0.05; a zero standard error is treated as deterministic and any positive difference counts as significant. | The zero-error shortcut contradicts § 4 for agent-executed dimensions. Binary dimensions should use the Wilson-based difference of § 8.1. |
| Rollout gate decision logic               | Policy reads verdicts, blockers and regressions.                                                                                              | Reads no interval, `pass^k` or under-sampled reason (§ 5 to § 7).                                                                         |
| Audit-harness `scripts/report-lineage.py` | Recomputes Wilson bounds for reports.                                                                                                         | Must extend to the signed statistics in § 10.                                                                                             |

## 12. Sources

- Miller, _Adding Error Bars to Evals: A Statistical Approach to Language Model Evaluations_, 2024:
  <https://arxiv.org/abs/2411.00640>
- Yao et al., τ-bench (introduces `pass^k`): <https://github.com/sierra-research/tau-bench>
- Ai2, olmo-eval (standard errors and minimum detectable effect in the development loop):
  <https://allenai.org/blog/olmo-eval>
- Terminal-Bench 2.0 (repeated runs with 95% intervals): <https://arxiv.org/abs/2601.11868>
- Newcombe, _Interval estimation for the difference between independent proportions: comparison
  of eleven methods_, Statistics in Medicine 17(8): 873–890, 1998.
- SkillsBench: <https://arxiv.org/abs/2602.12670>
- Bowyer, Aitchison and Ivanova, _Position: Don't use the CLT in LLM evals with fewer than a few
  hundred datapoints_, ICML 2025: <https://arxiv.org/abs/2503.01747>
- Chen et al., _Evaluating Large Language Models Trained on Code_, 2021 (the `pass@k` estimator):
  <https://arxiv.org/abs/2107.03374>

All tables in §§ 4, 6, 7 and 8 were computed with the Wilson formula above and the standard normal
quantiles `1.959963984540054` and `0.8416212335729143`, and were recomputed independently before
review. The exact comparison in § 5 was checked against the Wilson bound for every `n` up to 79,
every `c` and every threshold in steps of 0.01, with no disagreement.
