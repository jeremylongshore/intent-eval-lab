# Phase B audit-tests experiment rehearsal

This offline rehearsal answers two questions before an experiment owner spends
a model call. How much independent evidence does the public calibration
contain? Will the shipped Refiner refuse to score its own freshly generated
draft until someone supplies reviewed expectations?

The hosted original passed five case/criterion pairs across two distinct test
cases. The taxonomy judgment received three yes votes and two no votes. The
remaining upward score range on those five pairs is zero. Bootstrapping the
public original with a fixed clock produced 211 synthetic items. All lacked
expectations. The Refiner score adapter rejected the draft before invoking
the injected evaluator. [Recorded rehearsal](./expected.json) ·
[Calibration run, attempt 1](https://github.com/jeremylongshore/j-rig-skill-binary-eval/actions/runs/46749666429/attempts/1).

## Reproduce

Use a clean checkout of J-Rig and a local clone of the marketplace containing
commit `a9dd5c02a3793412ed35525efd460b399554be13`. The J-Rig clone must
also contain commit `8cda25b26d651479aa4b09095e559edc516f6711`, which
preserves the exact published prior. Build the Refiner from the selected
revision using its frozen lockfile. From the Lab repository, run the following
with absolute paths to those two checkouts.

```bash
git -C "$JRIG_CHECKOUT" switch --detach 04967faaa2e655e28f30952fa20b74feb33cfdad
pnpm --dir "$JRIG_CHECKOUT" install --frozen-lockfile
pnpm --dir "$JRIG_CHECKOUT" run build
node research/phase-b-audit-tests/rehearse.mjs "$JRIG_CHECKOUT" "$MARKETPLACE_CHECKOUT" > rehearsal.json
diff -u research/phase-b-audit-tests/expected.json rehearsal.json
```

The rehearsal reads the public skill, specification and prior directly from
their pinned Git objects. Bootstrap and admission use the shipped Refiner
functions. A runner that counts calls and throws on invocation makes accidental
scoring a test failure. Only counts, commitments and the admission outcome
leave the process.

## Remaining experiment work

The owner of the reserved cases must freeze them, their independently reviewed
expectations, acceptance criteria, grader and budget before evaluating proposed
edits. Keep the five public regression pairs separate from those cases. A person
or model that has seen the public proposal and its outcomes cannot retrospectively
establish that an existing case set was reserved before that proposal. A new
prospective experiment can use fresh reserved cases and a fresh proposal.
[Decision 127](../../000-docs/127-AA-AACR-phase-b-skill-refiner-target-2026-12-01.md).

The Refiner's assessment accepts reviewed capability coverage, reference items
for overlap checks, calibration judgments, adversarial examples, and an explicit
quality policy. Its review declaration is a caller attestation. The experiment
owner retains source and review provenance separately. A measured comparison
also needs real usage, a bounded proposal, fresh matched baseline and candidate
scores, and disposition of the shadow result. Human approval governs promotion.
[Refiner assessment and bootstrap contracts](https://github.com/jeremylongshore/j-rig-skill-binary-eval/blob/04967faaa2e655e28f30952fa20b74feb33cfdad/packages/refiner/README.md)
and [Skill Refiner plan 027](../../000-docs/027-PP-PLAN-skill-refiner-snoopy-fluttering-comet-v4-2026-05-26.md).
