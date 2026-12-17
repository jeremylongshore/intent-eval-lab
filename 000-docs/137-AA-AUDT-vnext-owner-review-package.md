# 137 · AA · AUDT — Evidence contract vNext: owner review package

| Field      | Value                                                                                                                                                                                                                                                                                                                               |
| ---------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Date**   | 2026-12-17                                                                                                                                                                                                                                                                                                                          |
| **Status** | **FOR OWNER REVIEW. NOTHING IS FROZEN. PRODUCTION SIGNING IS NOT RECOMMENDED YET.** The design is complete in the draft namespace. Of the 14 exit criteria in [132](./132-AT-DECR-evidence-vnext-isedc-review.md) § 9, one is met (E5), two are partly met (E6, E13), ten are not met, and E14 is the owner's own act.              |
| **Asks**   | Rulings on record 132's recommendations and on four design choices made since (§ 5). It does not ask for authority to sign.                                                                                                                                                                                                         |
| **Inputs** | Core RFC 017 and validation report 018 (`intent-eval-core` `000-docs/`); record [132](./132-AT-DECR-evidence-vnext-isedc-review.md); methods [129](./129-AT-STND-statistical-evidence-method-2026-12-12.md) to [131](./131-AT-STND-task-validity-and-held-out-split-method-2026-12-12.md); the adversarial review in RFC 017 § 16.1 |
| **Beads**  | `bd_000-projects-nyfw2.2.3` (this review); `bd_000-projects-nyfw2.2.7` (review findings); parent `bd_000-projects-nyfw2.2`                                                                                                                                                                                                          |

## 1. What the owner reserved, and what this package is

On 2026-12-16 the owner approved the architectural direction of Core RFC 017 and reserved one act:
production signing of permanent new predicate definitions. That act waits until a completed review
package is presented. The package must cover the council review, an adversarial review, schema
validation, compatibility tests and real-emitter validation.

This is that package. It reports each part with its evidence, and it says plainly what is not done.
Its recommendation is that the owner does **not** authorize a production signature now. The design
work is finished; the evidence from real runs that the council asked for does not exist yet.

## 2. What was built (all in the draft namespace)

Every change below is in `intent-eval-core` on `main`, under `urn:intent-eval-core:draft:vnext:*`
identifiers. The write validators refuse `rekor_production`, and the draft exports are documented as
outside semantic versioning. Released v1 behaviour is unchanged.

| Core PR | Commit    | What it added or fixed                                                                                                                                                                         |
| ------- | --------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| #151    | `84a7a96` | Revision 2: `measurement` on `gate-result/v1`, `case-ledger/v1`, `judge-card/v1`, `split-manifest/v1`, split-burn event, reason-code registry, limits profile, validators, conformance vectors |
| #152    | `520e6ef` | The three one-way-door findings: must-understand members, restrictive evidence that applies despite unknown values, `self_consistent_pass`                                                     |
| #153    | `618dab1` | Registry append-only and limits ratchet holes                                                                                                                                                  |
| #154    | `fcbbc88` | `runner` bound to `pins.harness`; declared byte length checked from below; four smaller rules                                                                                                  |
| #155    | `35d5ac5` | Judge card joined to the cell it graded; errored judge runs recorded; a cell decides the pass rate only                                                                                        |
| #156    | `bacd6c7` | Held-out claims bound to case content and suite                                                                                                                                                |
| #157    | `27fff92` | Salt reference on every salted digest; one digest encoding per member                                                                                                                          |

Before #157 the draft had 214 conformance vectors (166 negative); #157 added two more negatives and 100% statement and branch
coverage. Each rule added after the review came with vectors that fail on the code before it.

## 3. The reviews

### 3.1 Council review (done)

Seven seats reviewed six questions on 2026-12-16. Record [132](./132-AT-DECR-evidence-vnext-isedc-review.md)
keeps each seat's position and the dissent. Section 10 of that record lists eight changes to the
draft; all eight are in revision 2 (#151).

### 3.2 Adversarial review (done; all findings resolved in the draft)

An independent reviewer attacked the built draft on 2026-12-17. Two defects were fixed before #151
merged. Twelve design findings were recorded in RFC 017 § 16.1. All twelve are now resolved:

| Item | Finding (short)                                     | Resolution                                                                      | PR         |
| ---- | --------------------------------------------------- | ------------------------------------------------------------------------------- | ---------- |
| 1    | A later restrictive member would be ignored         | Must-understand list (`measurement.critical`), § 8 rule 7                       | #152       |
| 2    | An unknown burn cause un-burns a split              | Restrictive evidence applies once it verifies, § 8 rule 8                       | #152       |
| 3    | `counts_as_pass` overclaims                         | Renamed `self_consistent_pass`; coverage bound to cells; `runner` bound to pins | #152, #154 |
| 4    | Split binding by `case_id` only                     | Salted content digest per case and suite binding; reader limit stated           | #156       |
| 5    | Unknown registry version accepted, against the text | Text changed: a later registry version is not unknown; an unknown code is       | #153       |
| 6    | Append-only check misses `source` and deprecation   | Both checked; baseline pinned; no silent skip                                   | #153       |
| 7    | Limits ratchet skew                                 | Producer limit may not exceed the previous consumer ceiling                     | #153       |
| 8    | "Byte ceiling before parse" not possible            | Rule reworded; declared length checked from below                               | #154       |
| 9    | No baseline δ or pass^k threshold in a cell         | Stated: a cell decides the pass rate only                                       | #155       |
| 10   | Errored judge runs can hide false passes            | `errored_runs` per class; any on a gold-fail item makes the judge not fit       | #155       |
| 11   | No join key from a cell to a judge card             | Cell `judge` digests and an explicit join check                                 | #155       |
| 12   | Nits                                                | All resolved                                                                    | #154, #157 |

Record 132's E13 asks for an adversarial review of the **final** schema bytes. The review above was
of revision 2, and the bytes have changed since. A short re-review of the bytes the owner would pin
is still needed (§ 4, E13).

### 3.3 Schema validation and compatibility tests (done, in the draft)

- Every vector also states whether the producer JSON Schema accepts it, and a test checks that
  statement. Positive write vectors are always accepted by the schema.
- `compatibility.test.ts` proves that a `gate-result/v1` row carrying `measurement` is read by the
  released Core 0.13.0 reader with the member dropped, and refused by the v1 writer.
- RFC 017 § 12 states what 0.13.0 does **not** do: it has no "kept, not valid" outcome, one bad row
  fails a whole bundle, and a mixed bundle is unreadable. Those gaps block E1.

### 3.4 Real-emitter validation (partly done)

- Validation report 018 tested the design against two emitters with prototype rows, not real ones.
- On 2026-12-17 three real skills were evaluated with a real model (Claude Haiku 4.5, measured
  spend about USD 2.73 within the owner's USD 50 authority). Those runs used the released J-Rig
  evidence path, not `measurement`, so they do not satisfy E2. They did show that J-Rig reported
  `ship` for an errored run and exited 0 on a block. Both are fixed on J-Rig `main` (#523) and not
  yet released.

## 4. Exit criteria (record 132 § 9)

| #   | Criterion                                 | Status          | Evidence, or what is missing                                                                                                                                                                                                                                                                                                                                                                                                                              |
| --- | ----------------------------------------- | --------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| E1  | Reader release adopted                    | **Not met**     | Core 0.13.0 drops unknown keys, and the dashboard, gate and J-Rig pin it. It lacks the unknown-value outcome (RFC 017 § 12, gaps 1–3), and no consumer uses a reader that knows `measurement`.                                                                                                                                                                                                                                                            |
| E2  | Real rows from J-Rig                      | **Not met**     | J-Rig does not emit `measurement` or a case ledger yet.                                                                                                                                                                                                                                                                                                                                                                                                   |
| E3  | Real row from the second emitter          | **Not met**     | No paid `claude plugin eval` run has been made through the adapter. Cost fits within the remaining validation authority.                                                                                                                                                                                                                                                                                                                                  |
| E4  | Independent recomputation                 | **Not met**     | audit-harness does not yet recompute the new statistics. The draft validators recompute them, but that is the same implementation.                                                                                                                                                                                                                                                                                                                        |
| E5  | Conformance vectors and negative controls | **Met (draft)** | All nine named controls have vectors: counts vs statistics (MR-N01, MR-N17, MW-N01); unresolved ledger (MR-N02, MR-N03); `reported` as `executed` (MR-N04, MR-N23, MW-N04, MW-N05); unknown code (MR-N05, MR-N06, MW-N06, MW-N07); over-limit (MR-N07, MR-N25, MW-N09, MW-N10); dev as held-out (SP-N12 to SP-N14); replay from another revision (MR-N08, MR-N26); pass above not-pass cell (MR-N05, MR-N09, MW-N02); partial with pass (MR-N10, MW-N03). |
| E6  | Registry and limits published             | **Partly met**  | Registry v1 and the limits profile exist in the draft. The limits are not yet set from measured staging rows, because there are none.                                                                                                                                                                                                                                                                                                                     |
| E7  | Signer identity check                     | **Not met**     | The draft reader takes the signer class as input; the rollout gate has no first-party runner allowlist.                                                                                                                                                                                                                                                                                                                                                   |
| E8  | Correction path exercised                 | **Not met**     | No re-grade or correction row has been produced.                                                                                                                                                                                                                                                                                                                                                                                                          |
| E9  | Disclosure and third-party review         | **Not met**     | Depends on real rows (E2, E3).                                                                                                                                                                                                                                                                                                                                                                                                                            |
| E10 | Outside re-verification                   | **Not met**     | Nobody but the maintainer has re-verified a staging row.                                                                                                                                                                                                                                                                                                                                                                                                  |
| E11 | Predicate domain hardened                 | **Not met**     | CAA is set. DNSSEC is not (no DS record for the parent domain on 2026-12-17). The vNext URI pages do not resolve yet (the `case-ledger/v1` page returns 404), which is right while they are drafts.                                                                                                                                                                                                                                                       |
| E12 | Staging period                            | **Not started** | Needs E2 and E3 first: 30 days or 50 real rows, whichever is later.                                                                                                                                                                                                                                                                                                                                                                                       |
| E13 | Adversarial review record                 | **Partly met**  | RFC 017 § 16.1. The final bytes need a short re-review before E14.                                                                                                                                                                                                                                                                                                                                                                                        |
| E14 | Owner-signed authorization                | **Owner's act** | Not requested by this package.                                                                                                                                                                                                                                                                                                                                                                                                                            |

## 5. Rulings requested from the owner

None of these authorizes a signature. Each can be changed later, because nothing is frozen.

1. **Record 132's recommendations (Q1 to Q6 and E1 to E14).** Accept them as the baseline, or
   override any. The draft already follows them.
2. **Byte limit (item 8).** The reader still takes a caller-supplied byte count and checks it only
   from below. The alternative is an API that takes raw bytes. Recommended: keep it as built, because
   every caller hands parsed JSON today.
3. **Cell decision scope (item 9).** A cell decides the pass rate only. The baseline difference and
   pass^k are reported, and a policy decides on them. Recommended: keep it; a later revision can add
   thresholds as must-understand members.
4. **Digest encodings (item 12).** DigestSet for references, the prefixed string for body digests.
   Recommended: keep both, one per member.
5. **Staging length.** Record 132 records that six seats would accept 14 days in place of 30. That
   choice belongs to the owner when E2 and E3 are met.

## 6. Recommended order to reach the exit criteria

1. **E1:** release a Core reader with the "kept, not valid" outcome (RFC 017 § 11.1 step 2), then
   move the dashboard, gate and J-Rig onto a reader that knows `measurement`.
2. **E2, E3, E6:** J-Rig emits real rows and a real ledger on the staging log; one paid
   `claude plugin eval` run through the adapter, within the existing validation authority; set the
   limits from those rows.
3. **E4, E7, E8:** audit-harness recomputation; signer allowlist in the gate; one correction row.
4. **E9 to E12:** disclosure review, outside re-verification, DNSSEC, staging period.
5. **E13 then E14:** re-review the final bytes, then the owner signs or declines.

The platform readiness decision (`bd_000-projects-g0ziy.13`) comes before outreach to standards
bodies. That rule does not block any step above.

## 7. Provenance

- Core `main` at the time of writing includes #151 to #157 (`27fff92`).
- Real-run evidence is kept privately; it holds no client or partner data and is summarized in § 3.4.
- This package was assembled by the maintainer's agent session. It has not been reviewed by a second
  person.
