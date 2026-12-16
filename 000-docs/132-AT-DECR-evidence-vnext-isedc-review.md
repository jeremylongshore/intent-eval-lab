# 132 · AT · DECR — Evidence contract vNext: owner direction and council review before any freeze

| Field          | Value                                                                                                                                                                                                                                                                                                                                                              |
| -------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Date**       | 2026-12-16                                                                                                                                                                                                                                                                                                                                                         |
| **Status**     | **REVIEW COMPLETE. NOTHING IS FROZEN.** The owner set the direction on 2026-12-16 (§ 2). A seven-seat council then reviewed the open one-way doors (§ 6). Its recommendations are the working design for draft implementation. The first production signature of any new or amended predicate definition stays reserved to the owner (§ 9, § 12).                  |
| **Routing**    | Blueprint A § 2.3 Class 1 (immutable artifacts). This record is the council review that [128](./128-AT-DECR-platform-direction-trust-layer-and-rigor-2026-12-12.md) D5 requires before any production signing.                                                                                                                                                     |
| **Decides**    | Records eight owner decisions. Recommends answers to six implementation questions (Q1 to Q6) and fourteen exit criteria for the first production signature.                                                                                                                                                                                                        |
| **Supersedes** | Nothing. It amends the draft design in Core RFC 017 (§ 10 lists the changes) and leaves [064](./064-AT-DECR-evidence-bundle-predicate-compatibility-policy-2026-06-12.md), [085](./085-AT-DECR-isedc-kernel-onewaydoor-correction-2026-06-17.md) and [086](./086-AT-DECR-dr-082-erratum-skill-refiner-pass-v1-freeze-and-amend-2026-06-18.md) in force.            |
| **Inputs**     | Core RFC 017 (evidence contract vNext) and validation report 018 with its draft schema 018a, in the `intent-eval-core` repository under `000-docs/` · methods [129](./129-AT-STND-statistical-evidence-method-2026-12-12.md), [130](./130-AT-STND-judge-validity-method-2026-12-12.md), [131](./131-AT-STND-task-validity-and-held-out-split-method-2026-12-12.md) |
| **Council**    | CTO · General Counsel (GC) · CMO · CFO · Chief Standards Officer (CSO) · CISO · VP DevRel. Seven seats, run in parallel, each arguing from its own value system.                                                                                                                                                                                                   |
| **Beads**      | `bd_000-projects-nyfw2.2.3`; parent `bd_000-projects-nyfw2.2`; program `bd_000-projects-nyfw2`                                                                                                                                                                                                                                                                     |

## 1. Outcome

The design direction is settled and the contract is not ready to freeze. All seven seats named the same question, Q1, as the one a wrong answer is most costly to recover from, and all seven reached the same rule from different value systems:

> Sign only what a real emitter has filled from real output. Reserve everything else in public text, not in a signed schema.

Three findings change the draft:

1. **The draft requires members nothing can fill.** `reward_hack_flags` is required and no detector exists, so every signed row would carry an empty array that reads as "checked and clean". `case_ledger_digest` and `suite_role` are required and were constructed by hand in the validation fixtures.
2. **The reader fix covers unknown keys but not unknown values.** The draft closes eight value sets (method ids, the interval method and confidence, arms, roles, split names). A second statistics method or a 90% interval would be rejected by every deployed reader.
3. **`pass_k` will be misread.** The value is the chance that all k trials pass. Most practitioners read the name as pass@k, at least one of k, which overstates the claim.

None of these is signed anywhere, so each is free to fix today.

## 2. Owner direction (2026-12-16)

The owner approved Core RFC 017 as amended by report 018, with these decisions. They were not put to a vote.

1. **Option A.** One additive, optional object on `gate-result/v1`. Not a sibling predicate and not a `/v2`.
2. **`measurement`** is the proposed permanent name of that object.
3. **Two new predicates proceed:** `judge-card/v1` and `split-manifest/v1`.
4. **The case ledger is signed independently** and the row references its content digest.
5. **Decision reason codes are controlled and versioned**, with defined forward-compatibility behaviour.
6. **Evidence size limits are explicit** and set from measured workloads.
7. **Producers validate strictly; consumer readers are forward-compatible.**
8. **Existing signed evidence stays valid.**

**Authorized now:** architecture, implementation, testing and merging.

**Reserved to the owner:** the first production signature of any permanent new predicate definition, after the review package is presented: this record, an adversarial review, schema validation, compatibility tests and real-emitter validation. The owner's instruction is not to freeze the contract early.

## 3. Why a council

A predicate definition is permanent from its first production signature in the public transparency log (064, 085, 086). A mistake cannot be unsigned; it can only be corrected by a new row or a new version. The cost of a wrong call is asymmetric, so one reviewer is not enough. Each seat was given the same brief and asked to argue from its own value system, to name the seats it expected to disagree with, and not to seek consensus.

## 4. Lenses every seat applied

1. **Notary, not judge.** The platform's value is that a stranger can re-verify a signed claim.
2. **No skill-level aggregate (rule C3).** Statistics are per criterion and per cell.
3. **Harness-neutral.** More than one harness must be able to fill the evidence.
4. **Permanence.** A mistake signed in production cannot be unsigned.

## 5. The questions

| #   | Question                                         | Why it is costly                                                                                                                                             |
| --- | ------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Q1  | Names, shapes and the first frozen revision      | Member names and the required set are permanent from the first production signature of the amended `gate-result/v1`; a required member can never be relaxed. |
| Q2  | How the case ledger is signed                    | The reference shape spreads into every later predicate, and a predicate URI is permanent once signed.                                                        |
| Q3  | Reason-code registry and unknown codes           | An unknown code that an old consumer ignores is a silent pass that can never be recalled.                                                                    |
| Q4  | Evidence size limits                             | A limit frozen into a predicate can be raised but not tightened without breaking producers.                                                                  |
| Q5  | When the two new predicates are minted           | A predicate frozen before it has a real instance is corrected only by a `/v2` minted before `/v1` was used.                                                  |
| Q6  | Exit criteria for the first production signature | The first production signature is the freeze. Everything before it is reversible; nothing after it is.                                                       |

Facts the brief gave every seat: no real emitter produces these rows yet; the validation fixtures are constructed and several members have no source; no human-labelled gold set exists; the first-party plugin evaluation runner publishes no result schema; older consumers reject unknown fields until the merged reader fix is released and adopted; and the platform has one maintainer.

## 6. Per-question record

Each seat's recommended answer and accepted compromise are quoted as written. Full positions, with pros, cons and expected tensions, are in the session log (§ 13).

### Q1. Names, shapes and the first frozen revision

**Question.** NAMES. `measurement` and its member names (`cells`, `counts`, `interval`, `pass_k`, `baseline`, `judge`, `pins`, `split`, `suite_role`, `provenance_class`, `case_ledger_digest`, `run_completeness`, `reward_hack_flags`, `regraded_from`, `optimiser_row_ref`, `decision`) become permanent at first production signature. Which names or shapes, if any, must change BEFORE that signature, and which members should be held out of the first frozen revision until a real emitter fills them?

**Vote.**

- 7 of 7 (CTO, GC, CMO, CFO, CSO, CISO, VP DevRel): minimal first revision; hold unfilled members; rename before signing

**Primary tension.** No seat defended freezing the draft as written. The seats differ on how much to rename and on three members: `suite_role` (CFO hold, CSO optional, VP DevRel required, CISO gate-derived), the case ledger reference (CFO hold, CSO and VP DevRel optional, CISO typed object) and `regraded_from` (four seats hold; GC wants a general `supersedes`).

**Recommendation.**

**The first frozen revision of `measurement` holds only what a real emitter fills from real output.** Nothing in it is required-but-empty, and nothing is constructed.

- **Required in the first frozen revision:** `methods.stats`; `cells[]` with `cell`, `criterion_id`, `counts`, `interval` and `decision`; `pins.model_id`; `pins.harness`; `provenance_class`; `run_completeness`.
- **Optional in the first frozen revision:** `pass_all_k`, `baseline`, `pins.judge_model_id`, `suite_role` and the case ledger reference. The gate, not the schema, refuses a promotion that lacks the ledger. The gate takes the suite role from its own policy and treats a mismatch with the row as not-pass.
- **Held out, and reserved in the RFC text only:** `split`, `cells[].judge`, `methods.judge`, `methods.task`, `optimiser_row_ref`, `reward_hack_flags`, `criterion_type`, `sandbox_image_digest`, `mcp_recording_digest`, the `self_generated` arm and `regraded_from`. Each is added later as an optional member, once a real emitter fills it.
- **Renamed before any signature:** `pass_k` becomes `pass_all_k` (the value is the chance that all k trials pass, which readers confuse with pass@k); `grader_snapshot_sha256` becomes `grader_snapshot_digest`; `n` and `c` become `graded` and `passed`; `harness_failure_count` becomes `harness_failures`. Held-out members get their final names when they arrive: US spelling for the optimiser reference, spelled-out names for `f_u` and `l_adj`, and `integrity_flags` with a `detectors_run` list in place of a bare `reward_hack_flags` array.
- **Reshaped before any signature:** every reference to another signed artifact is a typed object (a digest plus the predicate or media type it points at), following the in-toto resource-descriptor form, not a bare string. Fields that repeat one another are removed or bound by an enforced equality rule: the `with` arm against the cell counts, `cell.model` against `pins.model_id`, and the interval method and confidence against `methods.stats`. The baseline interval states its confidence. Number encoding, rounding and the recompute tolerance are specified.
- **Readers accept unknown values.** Producers stay strict. A reader that meets a method id or enumerated value it does not know keeps the row and treats that cell as unverifiable, which is not-pass.
- **`reported` rows carry the digest of the source artifact**, and the definition says what is attested: that the bytes were ingested and the statistics recomputed, not that the other harness's result is true. `executed` is checked against the signer's identity; a row whose signer is not an allowed first-party runner is treated as `reported`.
- **Identifiers are bounded.** Every free-text identifier has a length and character-set limit, and real rows get a disclosure review before signing.
- **Invariants are enforced where they can be.** The draft JSON Schema carries none of the cross-field rules RFC 017 § 6 lists. They go in the write-side validator and are published as positive and negative conformance vectors.
- **A general correction link is designed before `regraded_from` is admitted.** GC's `supersedes` (a row reference plus a reason from a fixed list) is the starting shape.

**Dissent and how it is bound.** GC's `cell_determination` rename is not taken; GC accepted keeping `decision`. GC's `supersedes` and `source_artifact_digest` are taken, as GC would not bend on them. CFO's hold on `suite_role` and the ledger reference is met by making both optional and policy-enforced rather than required. CTO's and CISO's shared condition (no closed value set without an unknown-value rule; no empty flags array) is bound.

**Seat answers.**

_CTO, recommended:_

> Change before signing:
>
> 1. **Value extensibility.** Readers accept unknown method ids and enum values and mark the cell "unverifiable by this reader" rather than rejecting it.
> 2. **Remove redundancy that can disagree.** The `with` arm duplicates the cell's `n`/`c`. `cell.model` duplicates row-level `pins.model_id`, and a row can span several models. `interval.method` and `confidence` are already fixed by `methods.stats`. `pass_k.estimate`/`lower` follow from `k` plus the interval. Either remove these duplicates or make "duplicates must be equal" an enforced invariant.
> 3. **Baseline arms.** The `without` arm is nested inside the `with` cell and carries only `n`/`c`, so its harness failures, unknowns and ungraded counts are lost. Arms should reference sibling cell entries that carry full counts.
> 4. **Names.** Rename `n`/`c`, `f_u` and `l_adj` to readable names. Make suffixes consistent: `harness_failure_count` vs `ungraded`, `input_hash` vs `_digest`, `optimiser_row_ref` (also British spelling). Rename `grader_snapshot_sha256` to `_digest`.
> 5. **Typed references.** Replace bare digest strings with typed refs: `{predicate_type, digest}`.
> 6. **Fix a lie-by-default.** A required, empty `reward_hack_flags` when no detector ran asserts "nothing found." Require `detectors_run` alongside it, or hold the field out.
> 7. **Specify numerics.** The 1e-9 recompute tolerance contradicts the 6-decimal values in the fixtures. Define rounding and canonical number encoding.
> 8. **Enforcement.** Invariants 2–5 are not in 018a at all. Invariant 2 needs `gate_decision`, which is outside `measurement`. Publish them as normative conformance vectors, not just Zod code.
>
> Hold out until a real emitter fills them: `judge`, `split`, `optimiser_row_ref`, `reward_hack_flags`, `criterion_type`, `self_generated`, `sandbox_image_digest`.

_CTO, would accept:_

> Freeze names as drafted only if value-extensibility (1) and the reward-hack fix (6) land first.

_GC, recommended:_

> Make the four changes above. Add an ID pattern to every free-text identifier (`task_id`, `criterion_id`, `config_id`, `flag_id`, grader-derived names) that bans client or partner names. Leave out of the first frozen revision: `split`, `optimiser_row_ref`, `cells[].judge`, `integrity_flags`, `methods.task`, `criterion_type`, `sandbox_image_digest` and `mcp_recording_digest`. 018 shows all of them as constructed or absent.

_GC, would accept:_

> Keep `decision` if I'm outvoted. I don't bend on `supersedes` or `source_artifact_digest`.

_CMO, recommended:_

> Rename and hold out as follows.
>
> - **Rename:**
>   - `pass_k` to `pass_all_k`. The industry reads `pass_k` as pass@k, which overstates our claim.
>   - `cells[].cell` to `cells[].key`.
>   - `counts.n`/`c` to `graded`/`passed`. These letters come from the pass@k paper and repeat the same confusion.
>   - `optimiser_row_ref` to `optimizer_row_digest`. This matches the `_digest` suffix used everywhere else and the US spelling used by in-toto and OpenSSF.
> - **Hold out of the first frozen revision:**
>   - `split`
>   - `optimiser_row_ref`
>   - `cells[].judge`
>   - `methods.judge` and `methods.task`
>   - `reward_hack_flags`
>   - `criterion_type`
>   - `sandbox_image_digest`
>   - `mcp_recording_digest`
> - **How to hold them:** Name these as reserved in the public RFC text. Do not put them in the signed schema.

_CMO, would accept:_

> - If the held fields ship anyway: each must be optional, never required-but-empty, and the schema must reject an empty `reward_hack_flags` unless it names a detector.
> - The `pass_k` rename is not negotiable.

_CFO, recommended:_

> Frozen first revision:
>
> - `methods.stats`
> - `cells[]`, each with `cell`, `criterion_id`, `counts`, `interval`, `pass_k`, `baseline` and `decision`
> - `pins` with `model_id`, `judge_model_id` and `harness`
> - `provenance_class`
> - `run_completeness`
>
> Fix three things before signing:
>
> - (1) Rename `pass_k` to `pass_all_k`. The value is pass^k, not pass@k, and readers will confuse the two for as long as the name exists.
> - (2) Add `confidence` to `baseline.interval` so it matches the cell `interval`.
> - (3) `reward_hack_flags` is required and always an empty array today. Signed, that empty array tells a reader "checked and clean" when no detector ran. That is a permanent false statement, so hold the field back. When it arrives, it must name the detector that actually ran.

_CFO, would accept:_

> If CTO wins on breadth, every member that has no real source must be optional and absent. No field gets signed with constructed or empty-by-default values.

_CSO, recommended:_

> - Rename `case_ledger_digest` to `case_ledger`, `optimiser_row_ref` to `optimizer_attestation` and `regraded_from.bundle_digest` to `regraded_from.bundle`, each as a ResourceDescriptor. Rename `grader_snapshot_sha256` to `grader_snapshot`.
> - Spell out `f_u` and `l_adj`, or define them on the URI page.
> - Make `sandbox_image_digest` a real digest.
> - Readers accept any `algo:hex` digest. Readers treat the `wilson`, `0.95` and `iep-stats/1` constants as open values; producers stay strict.
> - First frozen revision requires: `methods.stats`, `cells` (`cell`, `criterion_id`, `counts`, `interval`, `decision`), `pins.model_id`, `pins.harness`, `provenance_class`, `run_completeness`.
> - Hold out until a non-constructed emitter fills them: `split`, `judge`, `criterion_type`, `reward_hack_flags`, `optimiser_row_ref`, `regraded_from`, `methods.task`, `sandbox_image_digest`, `mcp_recording_digest`. `suite_role` and the ledger reference ship as optional.

_CSO, would accept:_

> If held-out members ship anyway, they ship optional, never required. `reward_hack_flags` must not be a required-but-always-empty array.

_CISO, recommended:_

> Make these changes before the first signature:
>
> - Rename `grader_snapshot_sha256` to `grader_snapshot_digest`. The value is already prefixed, so the algorithm should not sit in the name.
> - Give `sandbox_image_digest` the digest pattern. It is a loose string today.
> - Turn `case_ledger_digest`, `optimiser_row_ref` and `regraded_from` into objects (`{digest, …}`), so a locator or log reference can be added later without a new key.
> - Make `reason` a registry enum (Q3).
> - Replace bare `reward_hack_flags` with `{detectors_run[], flags[]}`. An empty `detectors_run` means "not checked", never "clean".
> - Have the gate take `suite_role` from its own `TESTING.md` policy and treat a mismatch with the row as not-pass.
> - Enforce in the write-side Zod schema what JSON Schema 018a cannot express: the count arithmetic, `lower ≤ upper`, `n ≥ k` for `pass_k`, and the error-row exclusions. 017 §6 says "enforced by the schema", but 018a enforces none of these, so the claim is false today.
>
> Hold these out of revision 1: `judge`, `methods.judge`, `split`, `methods.task`, `optimiser_row_ref`, `regraded_from`, `criterion_type`, `mcp_recording_digest`.

_CISO, would accept:_

> If the full set is frozen anyway, each unfilled member must make the gate return not-pass when present, until a verifier rule for it ships.

_VP DevRel, recommended:_

> - Renames:
>
>   - `pass_k` → `pass_all_k`
>   - `grader_snapshot_sha256` → `grader_snapshot_digest`, since the value already carries the `sha256:` prefix
>   - `harness_failure_count` → `harness_failures`, since every other member of `counts` is a bare noun
>   - `optimiser_row_ref` → `optimizer_row_digest`, for US spelling and the `_digest` suffix used elsewhere
>   - `f_u` and `l_adj` → spelled-out names
>   - `regraded_from.input_hash` → `input_digest`
>   - `decision.reason` → `reason: {code, class}` (Q3)
>
> - Make `case_ledger_digest` optional in the schema; the gate refuses a row without it using `LEDGER_MISSING`.
> - Keep `suite_role` required. An emitter declares it as configuration, so that is honest; it is not a fabricated value.
> - Make `reward_hack_flags` optional. If present, it carries `detectors_run`. Today an empty array claims "checked, nothing found" when no detector exists at all.
> - Hold out of the first frozen revision: `split`, `cells[].judge`, `optimizer_row_digest`, `regraded_from`, `methods.task`.

_VP DevRel, would accept:_

> If the council keeps everything, then at minimum `pass_k` gets renamed and `reward_hack_flags` must name which detectors ran.

### Q2. How the case ledger is signed

**Question.** CASE LEDGER SIGNATURE. The ledger is independently signed and digest-referenced. Sign it as (a) a new predicate (`case-ledger/v1`), (b) a plain signed blob with no predicate, or (c) an additional subject of the existing statement? State what a verifier must be able to check.

**Vote.**

- 5 of 7 (CTO, GC, CMO, CSO, CISO): a: case-ledger/v1
- 2 of 7 (CFO, VP DevRel): b: signed blob with a format tag

**Primary tension.** CFO and VP DevRel hold that a typed predicate freezes a URI for an artifact with no real instance and one consumer. The majority holds that an untyped blob carries no subject and no meaning a verifier can check. All seven reject option (c).

**Recommendation.**

**The case ledger is a typed statement, `case-ledger/v1`, signed on its own and bound to the same subject as the row.** The predicate is not production-signed until a real J-Rig run has produced a ledger; until then it exists as a draft and on the staging log only.

- The row references the digest of the canonical ledger **content**, not the signature envelope, so re-signing never breaks the link.
- The ledger body names its own format, so it can be validated whichever way it is wrapped.
- A verifier must be able to check that: the digest matches; the signer is allowed by policy (by default the row's signer); the ledger has the same subject as the row; the ledger is in the transparency log; case ids are unique; and every cell's counts recompute from the ledger's cases.
- A ledger reference that resolves to nothing retrievable is not-pass.
- A digest of content that is not public is salted, because short content can be confirmed by brute force.

**Dissent and how it is bound.** CFO and VP DevRel preferred a signed blob. Their conditions are bound into the majority answer: the ledger body carries its own format id, and the predicate URI is not frozen until a real J-Rig ledger exists. CFO's stated compromise was exactly that.

**Seat answers.**

_CTO, recommended:_

> The row references the ledger's **payload** digest, not the envelope digest, so re-signing never breaks the link. A verifier must be able to check:
>
> - the digest matches;
> - the signer identity is permitted by policy (default: same as the row's signer);
> - the ledger has the same subject as the row;
> - log inclusion;
> - every cell's counts recompute from the ledger entries. This is the point of a notary: the counts are claims, the ledger is the evidence.

_CTO, would accept:_

> Option (b) only if the blob carries a self-describing `format: iep-case-ledger/1` and has a published schema.

_GC, recommended:_

> Use (a), held to staging until a real emitter produces a ledger. A verifier must be able to check five things:
>
> - the ledger bytes hash to `case_ledger_digest`;
> - the ledger was signed by the same identity as the row;
> - the ledger names the row's run;
> - the per-case statuses add up to each cell's `counts`;
> - every reference digest is salted wherever the referenced content isn't public.

_GC, would accept:_

> Accept (b) only if the row's schema records the ledger's media type and signer identity.

_CMO, recommended:_

> (a), signed in staging only, freezing at the same exit gate as `measurement` (Q6). A verifier must be able to check all of the following:
>
> - The ledger's digest equals the row's `case_ledger_digest`.
> - The ledger and the row are signed by the same Fulcio identity.
> - Per-case counts reconcile exactly with `cells[].counts`.
> - Case ids are unique.
> - The reference and null-run digests resolve.

_CMO, would accept:_

> (b), but only if the ledger carries its own `schema` id that Core validates. I reject (c).

_CFO, recommended:_

> Use (b). A verifier must be able to check all of these:
>
> - The blob's sha256 equals the row's `case_ledger_digest`.
> - The signature is valid and the signer is the same identity as the row's signer.
> - The blob has a transparency-log inclusion proof.
> - The ledger's case counts reconcile with each cell's `counts`.
> - Every case id is unique.

_CFO, would accept:_

> Accept (a) `case-ledger/v1` only after one real J-Rig ledger has been produced from a real run, so the shape is not designed from a constructed one.

_CSO, recommended:_

> Use (a), minted when the first real ledger exists. Until then it is staging-signed only. The row references the digest of the canonical ledger _content bytes_, not the envelope, so the reference survives either wrapping. A verifier must be able to check that:
>
> - the ledger's digest matches the reference;
> - the signer identity is allowed by policy;
> - the ledger's Rekor inclusion time is no later than the row's;
> - the ledger and the row bind the same skill or suite snapshot;
> - every `counts` value recomputes from the ledger's cases.

_CSO, would accept:_

> (b) as an interim, provided the content-digest reference rule is bound now.

_CISO, recommended:_

> Use (a), on `evals.intentsolutions.io` only. A verifier must be able to check all of these:
>
> - the referenced digest resolves to bytes it can retrieve; if it cannot, the result is not-pass;
> - the ledger is in Rekor and signed by an allowed identity matching the row's signer;
> - the ledger's subject equals the row's subject digest;
> - the per-cell case totals rebuild every `counts` object;
> - split assignments match the split manifest, once one exists.

_CISO, would accept:_

> I would accept a plain signed blob only if it is written into Rekor as a hashedrekord, every ledger entry carries the subject digest, and the verifier enforces the identity match.

_VP DevRel, recommended:_

> (b). A verifier must be able to check:
>
> - the blob's sha256 equals the row's `case_ledger_digest`;
> - the blob's signature verifies under the same identity policy as the row;
> - the `format` value is known to the verifier;
> - every case id in `cells`, and in the flags if present, appears in the ledger, with consistent counts.

_VP DevRel, would accept:_

> (a), but only after a real J-Rig run produces a ledger, and signed to staging first.

### Q3. Reason-code registry and unknown codes

**Question.** REASON CODES. What form does the versioned registry take, who may add a code, and what MUST an older consumer do with a code it does not know: block, treat as not-pass, or ignore?

**Vote.**

- 7 of 7 (CTO, GC, CMO, CFO, CSO, CISO, VP DevRel): versioned append-only registry in Core; unknown code is not-pass

**Primary tension.** CTO and CSO would let an older consumer act on an outcome class carried beside the code. CISO and VP DevRel hold that an unknown code is not-pass whatever class the row carries. GC wants every code tied to a decision record; VP DevRel wants a vendor namespace.

**Recommendation.**

**Reason codes live in a versioned, append-only registry file in Core, mirrored on the predicate domain.**

- Each entry gives the code, its definition, its outcome class and the version that introduced it. A code is never reused or redefined; it can only be deprecated.
- A code is added by a Core pull request that cites the lab method clause or decision record it implements.
- The row carries the code, its outcome class and the registry version.
- **An older consumer that meets an unknown code treats that cell as not-pass**, whatever class the row carries, and says so with the code and the upgrade path. It never ignores the code and never rejects the bundle.
- The row's top-level decision must agree with its cells. A pass above a not-pass cell is rejected by the verifier.
- A vendor or experimental namespace may exist in the syntax. It is never valid on a first-party production signature, and a consumer that does not know such a code treats it as not-pass like any other unknown.
- The registry documents how the codes relate to the existing free-text `gate_reasons`.

**Dissent and how it is bound.** CTO and CSO would trust the carried class on an unknown code. The stricter reading wins because an invented code must buy a forger nothing; the class is still carried, for display and for verifiers that know the code. VP DevRel's vendor namespace and GC's experimental prefix are merged: allowed in syntax, never on a first-party production signature.

**Seat answers.**

_CTO, recommended:_

> - The registry is a machine-readable, versioned JSON file in Core, mirrored at `evals.intentsolutions.io`. It is append-only: codes are never reused or redefined, only deprecated.
> - A code is added by Core PR, citing the lab method clause it implements.
> - An unknown code is treated as **not-pass for that cell**, recorded and surfaced. Never ignore it; never block the bundle.
> - The existing free-string `gate_reasons` needs a stated relationship to the new codes.

_CTO, would accept:_

> A closed enum per registry version, but only if unknown values are read as not-pass rather than rejected.

_GC, recommended:_

> Use the registry in Core. Unknown code means not-pass, never a rejected row and never ignored. The registry entry gives the meaning; the code is never interpreted from its name.

_GC, would accept:_

> A `x-` prefix for experimental codes, never valid in production signing.

_CMO, recommended:_

> Registry plus outcome class, as above. Each row carries `decision.outcome` alongside `reason` and the registry version.

_CMO, would accept:_

> Block instead of not-pass for `error`-class unknowns. Never ignore.

_CFO, recommended:_

> - The registry is a versioned JSON file in Core (`reason-codes/1`). Each code records its polarity (pass or not-pass) and the version it was introduced in.
> - Codes are never reused and never redefined.
> - Additions need a Core PR plus a lab DR line approved by the owner.
> - First set: the four codes from the methods (`UNDER_SAMPLED`, `JUDGE_UNVALIDATED`, `HELD_OUT_MISSING`, `CASE_INVALID`), plus `PASS_LOWER_BOUND` and `FAIL_LOWER_BOUND`. Nothing more.

_CFO, would accept:_

> Block-on-unknown is acceptable for the gate only, never for the dashboard or other readers.

_CSO, recommended:_

> - The registry is an append-only `iep-reasons/1` document at `evals.intentsolutions.io`. Each entry gives the code, its outcome class (pass, no-ship or error) and its method section.
> - Codes are added only through a lab method revision plus a Core PR, and are never removed or redefined.
> - Producers validate against a closed enum; readers accept any UPPER_SNAKE code.
> - An older consumer that sees an unknown code applies the carried class. If the class is unknown too, it treats the code as not-pass. It never ignores the code and never rejects the bundle, per DR-064 MIXING.

_CSO, would accept:_

> Treating every unknown code as not-pass with no class field. That is acceptable, though less informative.

_CISO, recommended:_

> - The registry is a versioned file in Core (`iep-reasons/N`), each code tied to a lab Decision Record. Codes are added only by a Core release, never by an emitter.
> - The row names the registry version it uses.
> - An old consumer treats any unknown code as **not-pass** for that cell and records it as not-covered.
> - Top-level `gate_decision` must agree with the cell decisions. An old consumer that ignores `measurement` entirely still sees `gate_decision`, so `pass` above a not-pass cell is rejected by the verifier.

_CISO, would accept:_

> If outvoted, a producer may add a class hint next to the code, but an unknown code is still not-pass whatever the hint says.

_VP DevRel, recommended:_

> - Core codes are added by a Core PR that cites a method doc or decision record.
> - Vendor codes live in their own namespace.
> - An unknown code is treated as **not-pass**, whatever class the row carries, and never as a validation failure. The reader surfaces: `unknown reason code X (registry v3); treated as not-pass; upgrade @intentsolutions/core`.

_VP DevRel, would accept:_

> If an unknown code blocks instead, the error must still name the code and the upgrade path.

### Q4. Evidence size limits

**Question.** SIZE LIMITS. What is limited (cells per row, bytes per row, ledger entries, flags), where is it enforced (producer schema, consumer, both), and what happens to an over-limit row?

**Vote.**

- 7 of 7 (CTO, GC, CMO, CFO, CSO, CISO, VP DevRel): limit on both sides; never truncate; consumer ceiling above producer limit

**Primary tension.** Where the numbers live: CFO, CSO and CMO want a versioned limits profile outside the frozen predicate; CTO wants ceilings in the predicate's normative text. No seat would set numbers before real workloads are measured.

**Recommendation.**

**Limits are enforced on both sides, never by truncation, and the numbers stay out of the frozen predicate.**

- Limited: cells per row, serialized bytes per row, flags, skipped-grader entries, string lengths, ledger entries and ledger bytes.
- The numbers live in a versioned limits profile shipped with Core. Consumer ceilings sit above producer limits and only ever rise, so a producer limit can be raised without breaking deployed readers.
- A producer over its limit refuses to emit and splits the evidence into several rows. Splitting is safe because no aggregate depends on rows staying together.
- A consumer checks the byte ceiling before parsing or verifying. An over-limit row is not-pass and recorded as not covered. It never crashes the consumer and never defaults to pass.
- The first numbers are set from measured staging runs, below the transparency log's entry limit. Until then the limits are provisional.

**Dissent and how it is bound.** CTO wanted ceilings in the predicate's normative text. The profile is preferred because a tightened frozen limit would break producers; CTO's ratchet (tight producer limit, looser consumer ceiling, ceilings only rise) is adopted in full.

**Seat answers.**

_CTO, recommended:_

> - Limit cells per row, flags per row, `skipped_graders` length, string lengths, canonical payload bytes per row, and ledger entries and bytes.
> - A producer must split an over-limit row into several rows. This is safe because C3 means no aggregate depends on rows staying together. It must never truncate.
> - A consumer treats a row above the ceiling as invalid (not-pass for those cells) and never truncates it silently.
> - Put the ceilings in the predicate's normative text, below the transparency log's entry limit.

_CTO, would accept:_

> A producer-only limit at first, with the consumer ceiling added before production.

_GC, recommended:_

> Enforce in both. Producers reject an over-limit row before signing. A consumer records an over-limit row as not covered, not as pass. Ledger entries are limited in the ledger predicate.

_GC, would accept:_

> A consumer ceiling of ten times the measured maximum.

_CMO, recommended:_

> Provisional limits, enforced in staging, finalized from at least 30 days of real staging rows before the freeze.

_CMO, would accept:_

> Fix the numbers now, as long as they sit only in the reader and writer schemas and never in signed predicate text.

_CFO, recommended:_

> - Limit:
>
>   - cells per row
>   - bytes per serialized row
>   - `skipped_graders`
>   - flags per row
>   - ledger entries
>   - ledger bytes
>
> - Producers enforce the limits strictly and refuse to emit over them. Consumers enforce the same profile.
> - A consumer that receives an over-limit row records it as not-covered or not-pass and never crashes.
> - A producer that is over the limit splits the evidence into several rows and never truncates.
> - Set the first numbers at 4× the largest real J-Rig suite measured.

_CFO, would accept:_

> Generous limits inside the schema are acceptable, as long as they are only ever raised.

_CSO, recommended:_

> - Limit cells per row, serialized predicate bytes, flags, skipped-grader entries, string lengths and ledger entries.
> - Producers enforce the limits strictly. Consumers enforce a higher ceiling as a resource guard, and that ceiling may only rise.
> - A producer over the limit splits the evidence into multiple rows and never truncates, because truncation forges completeness.
> - A consumer reading a row over its ceiling marks the row not-covered and does not reject the bundle.

_CSO, would accept:_

> Schema `maxItems` only if those values are only ever raised.

_CISO, recommended:_

> - Set the producer limits from measured workloads.
> - Set the reader limits at a fixed multiple of those, so raising a producer limit later does not break readers.
> - An over-limit row gets not-pass with `EVIDENCE_OVER_LIMIT`, is recorded as not-covered, and must never crash the consumer or default to pass.

_CISO, would accept:_

> I would accept enforcement on the consumer side only, but never a check that runs after the JSON has been parsed.

_VP DevRel, recommended:_

> - Over the limit at the producer: refuse to emit, never truncate. The error names the limit, the measured value, where the limit is defined and the fix, for example `cells=1240 exceeds 1000 (core 0.13 limits); split rows by task_id`.
> - Over the limit at the consumer: the row is invalid, which means not-pass.
> - Publish the sharding rule (one row per task) alongside the limits.

_VP DevRel, would accept:_

> Equal limits on both sides, provided any raise ships as a reader-first release.

### Q5. When the two new predicates are minted

**Question.** NEW PREDICATES. Mint `judge-card/v1` and `split-manifest/v1` in the same release as `measurement`, or hold each until one real instance exists (a real human-labelled gold set; a real burned split)? What is the cost of freezing a predicate that has never had a real instance?

**Vote.**

- 7 of 7 (CTO, GC, CMO, CFO, CSO, CISO, VP DevRel): hold each predicate until its first real instance

**Primary tension.** None on the outcome. Each seat expected CMO to argue for minting all three together; CMO argued instead that authorship lives in the published methods and the first real signed row.

**Recommendation.**

**`judge-card/v1` and `split-manifest/v1` are designed and built now as drafts, and each is production-signed only when its first real instance exists.** The owner's decision to proceed with both stands; this settles when, not whether.

- `judge-card/v1` waits for a real gold set labelled by at least two human annotators. `split-manifest/v1` waits for a real split that has been created and burned. Each predicate gets its own release.
- The matching `measurement` members (`judge`, `split`) are held out on the same timeline (Q1).
- Two lifecycle errors in the sketch are corrected first: burning a split is a separate signed event, not a status inside an immutable manifest; and a judge card records when it was measured, not a staleness flag.
- Before any judge card is signed: written annotator consent, pseudonyms salted per card and never stable across cards, salted gold-label digests, and no client content in the card.

**Dissent and how it is bound.** No dissent. CISO's and CMO's compromise (mint both on staging only, with no production signature before a real instance) is the adopted answer, not a fallback.

**Seat answers.**

_CTO, recommended:_

> Hold `judge-card/v1` until the first real human-labelled gold set exists. Hold `split-manifest/v1` and a split-burn event until the first real split exists. Add each later as an additive member.

_CTO, would accept:_

> Sign both first to the staging log with real instances, and freeze only after each has its first real instance.

_GC, recommended:_

> Hold each one. The judge card also needs four things first:
>
> - a written annotator consent form;
> - pseudonyms salted per card, never stable across cards;
> - salted gold-label digests;
> - no client content in the card.

_GC, would accept:_

> Mint both in staging only, using a non-final URI.

_CMO, recommended:_

> Design both predicates now and keep them as schemas in Core marked draft. Production-sign each only with its first real instance: a real gold set for the card, a real burned split for the manifest.

_CMO, would accept:_

> Mint both together, but staging-only, with an explicit "no production signature without a real instance" binding.

_CFO, recommended:_

> Mint `judge-card/v1` after one real gold set and one real card. Mint `split-manifest/v1` after one real split has been created and burned. Each predicate gets its own release.

_CFO, would accept:_

> Mint them together only if both real instances exist by then.

_CSO, recommended:_

> Mint each one when its first real instance has been staging-signed: a two-annotator gold set for `judge-card/v1`, a burned split for `split-manifest/v1`. Freezing early costs a permanent URI, a three-year support floor under DR-064 once a successor exists, and a public record showing we froze before we measured.

_CSO, would accept:_

> Publish their specs as `PROPOSED` with no production signing.

_CISO, recommended:_

> Hold each predicate until its real instance exists. A predicate that has never had a real instance has a forgery cost of zero. A made-up card that validates is indistinguishable from a real one, because no verifier has ever exercised the rule that would reject it. Freezing one also puts a permanent untested promise in Rekor. Releasing these predicates and the matching `measurement` members (`judge`, `split`) on the same timeline is right.

_CISO, would accept:_

> If they are frozen early, every row referencing them gets not-pass until a verifier proves a real instance resolves.

_VP DevRel, recommended:_

> Ship `measurement` first. Hold each predicate until its first real instance validates against its draft.

_VP DevRel, would accept:_

> Mint both, but on staging only, with no production signature until a real instance exists.

### Q6. Exit criteria for the first production signature

**Question.** EXIT CRITERIA FOR FIRST PRODUCTION SIGNATURE. List the conditions the owner should require before authorizing it. Should rows be signed to a staging transparency log or under a clearly non-final identifier first, and for how long?

**Vote.**

- 6 of 7 (CTO, CMO, CFO, CSO, CISO, VP DevRel): staging log, final URIs
- 1 of 7 (GC): staging log, non-final URI

**Primary tension.** GC alone would stage under a non-final identifier. Six seats hold that a draft identifier is one more permanent name and leaves the real path untested. All seven set a floor of 30 days and accept 14 as a compromise under conditions.

**Recommendation.**

**Rows are signed to the staging transparency log under the final identifiers. No draft identifier is created.** The first production signature needs every exit criterion in § 9 and an owner-signed authorization that names the exact bytes.

- The staging period lasts the later of 30 days or 50 real rows across both emitters, with no shape change in its last 14 days. A shape change restarts the clock.
- The authorization record pins the sha256 of the schema bytes, the reason-code registry version and the list of predicate URIs. A record that contradicts the artifact stops the signing; a build agent does not resolve the contradiction itself.

**Dissent and how it is bound.** GC's non-final staging identifier is not taken. GC's own constraints are bound instead: the owner-signed record that pins the schema bytes, and a disclosure and consent review of real rows before signing.

**Seat answers.**

_CTO, recommended:_

> 1. The Core reader release is published, and every first-party consumer's pin is verified on it.
> 2. Value-extensibility tests run against the old pinned readers.
> 3. J-Rig emits rows with a real ledger, resolved model ids and the time-out classification (gaps J1–J3).
> 4. The plugin-eval adapter is validated on one paid real run, confirming the per-run field names.
> 5. A second-language implementation recomputes every statistic within a specified numeric encoding.
> 6. Positive and negative conformance vectors are published.
> 7. The registry is published.
> 8. Limits are set from measured runs.
> 9. A regrade row has been exercised.
> 10. The staging soak lasts the later of 30 days or 50 real rows across both emitters, with zero shape changes in its final 14 days.

_CTO, would accept:_

> 14 days, provided items 1, 2 and 5 are complete.

_GC, recommended:_

> The owner should require all of the following before signing:
>
> - **Signed authorization record.** A DR signed by the owner that pins the sha256 of the exact schema bytes, the reason-code registry version and the URI list.
> - **Reader fix adopted.** The reader release is published and verified in every first-party consumer.
> - **Real rows, not fixtures.** At least one row from each emitter built from real runs (no constructed fields), with a real ledger.
> - **Plugin-eval field names.** The per-run field names for `claude plugin eval` confirmed from one paid run.
> - **Disclosure review.** A review of every string and digest in those rows for client or partner names.
> - **Third-party permission.** For every `reported` source, permission or licence terms recorded.
> - **Trademark wording.** A nominative-use note for naming third-party harnesses in `pins.harness`, with no implied endorsement.
> - **Correction procedure.** A written procedure for `supersedes`.
> - **Staging run.** Signing to the staging log only, under a non-final URI, for at least 30 days or 50 rows from both emitters, whichever comes later.
> - **No draft identifier in production.** A non-final identifier in the production log is still permanent.

_GC, would accept:_

> 14 days of staging if the disclosure review comes back clean.

_CMO, recommended:_

> The owner requires all of the following before authorizing the first production signature:
>
> 1. The reader-schema release is out, and every first-party consumer is verified on it (deploy order steps 1–2).
> 2. J-Rig produces rows from real runs: a resolved model id, a real case ledger, and no constructed fields.
> 3. One real `claude plugin eval` run has confirmed the adapter's field names. Otherwise the record says plainly that the first revision covers one emitter only.
> 4. An independent recomputation agrees within `1e-9`.
> 5. Every signed invariant is enforced in all three layers (DR-085 D5).
> 6. Reason-code registry version 1 is published.
> 7. Size limits come from measured staging rows.
> 8. Someone outside the maintainer re-verifies a staging row using only the public docs.
> 9. Staging has run for at least 30 days and one full dogfood release cycle, whichever is later, and includes at least one `UNDER_SAMPLED` or FAIL row.

_CMO, would accept:_

> 14 days of staging, but criteria 1, 2, 4, 5 and 8 are mandatory.

_CFO, recommended:_

> Before the first production signature, require all of these:
>
> - (1) The Core reader release is published and every first-party consumer has adopted it, proven by a test across each pinned version.
> - (2) One real J-Rig run, not a fixture, has emitted every frozen member without constructed values, and J1–J3 are fixed.
> - (3) One real `claude plugin eval` run confirms the per-run field names. It runs with `--runs` high enough to clear method 129's floors and a budget ceiling set in advance and recorded through `cost_record_ref`.
> - (4) An independent implementation recomputes every statistic within `1e-9`.
> - (5) The tests that reject invariant violations pass.
> - (6) Rows have been signed to the Sigstore staging log for at least 30 days and at least 20 real gate runs across at least 2 repositories, whichever comes later, with zero unplanned schema changes. Any change restarts the clock.
> - (7) An adversarial review record exists.

_CFO, would accept:_

> 14 days, if count (6) is met and no change happened.

_CSO, recommended:_

> Require all of the following before the first production signature:
>
> - The reader release has shipped and every first-party consumer has adopted it (deploy order step 2, proven by consumer pins).
> - Real staging-signed rows exist from both emitters, with no constructed fields.
> - `report-lineage` recomputes every statistic independently.
> - Negative tests pass, plus a compatibility matrix against Core 0.10 to 0.12.
> - A stranger has re-verified a row using only public docs.
> - The URI page resolves, with DNSSEC and CAA in place.
> - One in-toto maintainer has given an informal, unfiled read of the reference shapes.
> - There is a "no production signature ever existed" attestation for every amended shape.
> - The staging period lasts at least one consumer upgrade cycle and never less than 30 days.

_CSO, would accept:_

> Drop the maintainer read, but keep the stranger re-verification.

_CISO, recommended:_

> Require all of these before the owner authorizes the first production signature:
>
> 1. The reader schema is released and adopted by every first-party consumer, proven by a pinned old consumer reading a vNext row without rejecting it.
> 2. An adversarial negative test suite in which every attack below produces not-pass from the verifier or the gate:
>    - counts that disagree with the statistics;
>    - a ledger digest that resolves to nothing;
>    - `reported` presented as `executed`;
>    - an unknown reason code;
>    - an oversized row;
>    - a dev-split result presented as held-out;
>    - a row replayed from another revision;
>    - `gate_decision: pass` over a not-pass cell;
>    - `partial: true` with a pass.
> 3. `executed` is checked against the signer's identity: the Fulcio OIDC subject must be on an allowlist of first-party runner workflows. Otherwise the row is treated as `reported`.
> 4. Real rows, not constructed ones, from both emitters, with every frozen member filled, and statistics recomputed independently.
> 5. The case ledger signed and retrievable.
> 6. DNSSEC and CAA in place on `evals.intentsolutions.io`, the signing trust root provisioned, and no `labs.` URI anywhere.
>
> Staging: sign to Sigstore staging Rekor with the **final** URI string, for at least 30 days and at least 2 emitters' real rows, with the rollout gate consuming them in shadow mode. Do not use a non-final identifier: a `-draft` URI signed into production Rekor becomes permanent junk.

_CISO, would accept:_

> I would accept 14 days of staging, but none of the six criteria can be waived.

_VP DevRel, recommended:_

> Require all of these:
>
> - Core reader release published, and every first-party consumer moved onto it (017 §7).
> - J-Rig gaps J1–J3 closed.
> - One real, paid `claude plugin eval` run, with its per-run field names verified (P2) and full model ids in the pins (P4).
> - No required field filled by hand in either emitter.
> - Conformance fixtures published, positive and negative, with expected error text.
> - Reason-code registry v1 and the limits table published.
> - A Saturday test: someone outside the core team uses only the docs to produce a valid row, then correctly explains one rejection.
> - A staging soak of at least 30 days.

_VP DevRel, would accept:_

> The outside tester may be someone under a confidentiality agreement.

## 7. Council memos

### CTO

_Theme:_

> Each question asks the same thing: is the shape learned from evidence, or authored ahead of it? Required fields with no source, closed values, lifecycle state inside immutable objects, and predicates with no instance are all authorship claims about to be signed.

_Most costly to recover from:_

> Q1. Closed values and redundant fields inside `gate-result/v1` contaminate the platform's main predicate, which cannot be versioned away cheaply. A mistake in a new predicate can be abandoned; a mistake in `gate-result/v1` stays in every row.

_Binding constraint requested:_

> No signed field may be required unless a real emitter fills it from real output. No closed value set may ship in `measurement` unless readers treat unknown values as unverifiable rather than invalid.

### GC

_Theme:_

> Every question asks what our signature commits us to about third parties: other harnesses, annotators, clients, skill authors. Each time, the permanent public log is being asked to carry material we haven't checked we may publish, or haven't committed to stand behind.

_Most costly to recover from:_

> Q1. A signed field that accuses someone (`reward_hack_flags`), or that blurs what we observed with what someone else told us (`reported` without a source digest), can't be withdrawn. And with no general way to supersede a row, every correction becomes interpretation done off the record.

_Binding constraint requested:_

> No production signature until an owner-signed DR records the hashed schema bytes and a completed disclosure and consent review. Any record that contradicts the artifact stops the signing. A build agent must not resolve the contradiction itself.

### CMO

_Theme:_

> Authorship comes from the first real signed row and the published method, not from how many names we reserve. Every question has the same shape: sign only what a real emitter has filled, and reserve everything else in public text, not in signed schemas.

_Most costly to recover from:_

> Q1. `measurement` sits on a predicate that is already production-signed. A wrong member name or shape signed into `gate-result/v1` can only be fixed by a sibling field or a `/v2` of the flagship predicate, the scar this council exists to prevent. `pass_k` is the most likely case of a signed misreading that inflates what we claim.

_Binding constraint requested:_

> No field, predicate or reason code is production-signed until a real (not constructed) emitter instance has filled it in staging. A required field that is always empty is not allowed on a signed row.

### CFO

_Theme:_

> The design is complete, but its evidence is constructed. Every question comes down to the same split: real fields get frozen now, speculative ones get held back. Because DR-064 makes additions cheap and removals impossible, waiting has no lasting cost and freezing too early does.

_Most costly to recover from:_

> Q1. Each name and required member in the first signed revision carries a support obligation of three years or more, and a wrong one can only be fixed with `/v2`. The signed empty `reward_hack_flags` would be a permanent statement that rows were "checked and clean" when nothing was checked. Q5 is the same risk on a larger scale, but it is easier to hold back.

_Binding constraint requested:_

> No member may be signed into production unless a real emitter has filled it from real output. Any field without a real source stays absent, never constructed and never empty-by-default.

### CSO

_Theme:_

> The contract is being frozen ahead of the things it refers to. DR-064 additivity makes deferral free. The only irreversible mistakes are the required set and the cross-artifact reference shape, and those are where the scrutiny should go.

_Most costly to recover from:_

> Q1. A field that starts required can never be relaxed, and a bare-string reference shape spreads into every later predicate. Both would be visible permanently to any in-toto reviewer before we ever file.

_Binding constraint requested:_

> No member enters the first production-signed revision unless a non-constructed emitter has filled it in staging-signed rows. Every cross-artifact reference uses the in-toto ResourceDescriptor/DigestSet form.

### CISO

_Theme:_

> Self-assertion is the risk in every question:
>
> - `provenance_class`, `suite_role`, `split.evaluated` and reason codes are all set by the producer;
> - the counts are only consistent if something checks them;
> - a digest only counts if the referenced object can be retrieved.
>
> The design leaves enforcement in prose (017 §6 says "enforced by the schema" for rules 018a cannot express). Each such gap is a path to a forged pass.

_Most costly to recover from:_

> Q1. A signed required `reward_hack_flags: []`, or a producer-chosen `suite_role`, becomes a permanent row asserting a clean or capability-class result that nothing checked. Corrections are new rows, but the false claims stay in Rekor forever.

_Binding constraint requested:_

> Nothing that decides a result may be ignored. An unknown code, an unknown value in a decisional field, a reference that cannot be retrieved, an over-limit row, or a self-declared claim that does not match signer identity or gate policy produces not-pass at the consumer. None of these may ever be skipped silently or default to pass.

### VP DevRel

_Theme:_

> In every question, honesty and low friction point the same way. Required fields that can't be filled, empty arrays that look like a clean check, and predicates with no real instance all teach outside developers that to emit a valid row you have to make something up.

_Most costly to recover from:_

> Q1. Field names and required-ness cover every row ever signed. A misread `pass_k` or a fabricated ledger digest can never be corrected; Q2–Q5 can be fixed later with an additive change.

_Binding constraint requested:_

> No member may be required in the first frozen revision unless both J-Rig and the `claude plugin eval` adapter fill it from real output. A field only one emitter can fill fails the harness-neutral lens.

## 8. Cross-cutting findings

```text
Q1 names and first revision   7-0  minimal revision; hold unfilled members   <- most costly: 7 of 7 seats
Q2 case ledger                5-2  typed predicate (CFO, VP DevRel: blob)
Q3 reason codes               7-0  append-only registry; unknown = not-pass
Q4 size limits                7-0  both sides; never truncate; profile, not predicate
Q5 new predicates             7-0  hold each until a real instance
Q6 first signature            6-1  staging log, final URIs (GC: non-final URI)
```

**Most costly to recover from.** All seven seats named Q1. A wrong name or required member in `gate-result/v1` sits in every later row of the platform's main predicate, and a required member can never be relaxed.

**Binding constraints.** These hold whatever else changes:

- No member, predicate or reason code is production-signed until a real emitter has filled it on the staging log.
- No required member may be empty by default or constructed.
- No closed value set ships unless readers treat unknown values as unverifiable (not-pass) rather than invalid.
- Nothing that decides a result may be ignored or default to pass.
- Every reference to another signed artifact is a typed object, not a bare string.
- No production signature without an owner-signed record that pins the schema bytes and a completed disclosure and consent review.

**Adversarial integrity.** Three questions were unanimous on the outcome, which is unusual for this council. The agreement is not a prompt failure: the seats reached it from opposed premises (support cost, forgery cost, standards first impressions, developer friction, what a signature commits the company to) and they disagree on the details recorded above. The dissent that was expected and did not appear is CMO arguing to mint everything at once. CMO argued instead that authorship lives in the published methods and the first real signed row.

**Claims checked against the draft.** The seats' statements about draft schema 018a were verified by reading it: the eight required top-level members include `reward_hack_flags`, `case_ledger_digest` and `suite_role`; eight value sets are closed by `const` or `enum`; the schema has no size limits; and it has no conditional rules, so none of the cross-field invariants in RFC 017 § 6 is enforced by it. The `pass_k` example value 0.7158 equals C(18,3)/C(20,3), the all-k-pass estimate.

## 9. Exit criteria for the first production signature

The council recommends the owner require all of these. The right-hand column shows which seats asked for each.

| #   | Criterion                                 | What must be true                                                                                                                                                                                                                                                                                                                                                                   | Asked for by                            |
| --- | ----------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------- |
| E1  | Reader release adopted                    | The Core reader release is published and every first-party consumer is verified on it, including an older pinned consumer that reads a vNext row without rejecting it and without treating an unknown value as valid.                                                                                                                                                               | CTO, GC, CMO, CFO, CSO, CISO, VP DevRel |
| E2  | Real rows from J-Rig                      | J-Rig emits rows from real runs with every frozen member filled, a real case ledger, resolved model ids and the time-out classification. No constructed values.                                                                                                                                                                                                                     | all seven                               |
| E3  | Real row from the second emitter          | One real paid `claude plugin eval` run confirms the adapter's per-run field names and full model ids. If that run is not made, the record says plainly that the first revision was validated on one emitter.                                                                                                                                                                        | CTO, GC, CMO, CFO, CISO, VP DevRel      |
| E4  | Independent recomputation                 | A second implementation recomputes every signed statistic under the specified number encoding.                                                                                                                                                                                                                                                                                      | CTO, CMO, CFO, CSO, CISO                |
| E5  | Conformance vectors and negative controls | Published positive and negative vectors. Each of these yields not-pass: counts that disagree with the statistics; a ledger digest that resolves to nothing; `reported` presented as `executed`; an unknown reason code; an over-limit row; a dev-split result presented as held-out; a row replayed from another revision; a pass above a not-pass cell; a partial run with a pass. | CTO, CFO, CSO, CISO, VP DevRel          |
| E6  | Registry and limits published             | Reason-code registry version 1 and the limits profile are published, with limits set from measured staging rows.                                                                                                                                                                                                                                                                    | CTO, CMO, VP DevRel                     |
| E7  | Signer identity check                     | `executed` is honoured only for signers on the first-party runner allowlist.                                                                                                                                                                                                                                                                                                        | CISO                                    |
| E8  | Correction path exercised                 | A re-grade or correction row has been produced and verified, and the correction procedure is written.                                                                                                                                                                                                                                                                               | CTO, GC                                 |
| E9  | Disclosure and third-party review         | Every string and digest in the real rows is reviewed for client or partner names; permission or licence terms are recorded for every `reported` source; third-party harness names are used nominatively with no implied endorsement.                                                                                                                                                | GC                                      |
| E10 | Outside re-verification                   | Someone other than the maintainer re-verifies a staging row, and explains one rejection, using only the public documentation.                                                                                                                                                                                                                                                       | CMO, CSO, VP DevRel                     |
| E11 | Predicate domain hardened                 | The predicate URI pages resolve; DNSSEC and CAA are in place on the predicate domain; the signing trust root is provisioned.                                                                                                                                                                                                                                                        | CSO, CISO                               |
| E12 | Staging period                            | The later of 30 days or 50 real rows across both emitters on the staging log, under the final identifiers, with the gate consuming them in shadow mode and no shape change in the last 14 days.                                                                                                                                                                                     | all seven                               |
| E13 | Adversarial review record                 | A written adversarial review of the final schema bytes exists.                                                                                                                                                                                                                                                                                                                      | CFO                                     |
| E14 | Owner-signed authorization                | A decision record signed by the owner pins the sha256 of the schema bytes, the registry version and the URI list.                                                                                                                                                                                                                                                                   | GC                                      |

Six seats would accept a 14-day staging period in place of 30 if their named criteria are met with no shape change. CSO also asked for an informal, unfiled read of the reference shapes by an in-toto maintainer and would drop it if E10 holds; it is not listed because outreach to standards bodies waits for the platform readiness decision.

## 10. Changes this makes to the draft design

These amend Core RFC 017 and draft schema 018a. They are draft changes; none is a freeze.

- Shrink the required set of `measurement` to the members listed under Q1 and make the rest optional or held out.
- Rename `pass_k`, `grader_snapshot_sha256`, `n`, `c` and `harness_failure_count` as listed under Q1.
- Replace bare digest strings that point at other signed artifacts with typed reference objects.
- Remove duplicated fields or bind them with an enforced equality rule; state the baseline interval's confidence; specify number encoding and tolerance.
- Add the reader rule for unknown values and the `reported` source digest.
- Restructure `decision` to carry a registry code, its outcome class and the registry version; create the registry and the limits profile in Core.
- Move the cross-field invariants into the write-side validator and publish conformance vectors; correct the RFC's statement that the schema enforces them.
- Add `case-ledger/v1` as a draft predicate; keep `judge-card/v1` and `split-manifest/v1` as drafts; model split burning as its own event.

## 11. Implementation directives

| Work                                                                                                           | Owning repository            | Gate                                      |
| -------------------------------------------------------------------------------------------------------------- | ---------------------------- | ----------------------------------------- |
| Release the forward-compatible reader schemas; add the unknown-value rule                                      | intent-eval-core             | Before any consumer migrates              |
| Migrate first-party readers (dashboard, J-Rig, rollout gate) to the reader schemas                             | each consumer                | Before Core ships `measurement`           |
| Revise RFC 017 and the draft schema per § 10; registry; limits profile; conformance vectors                    | intent-eval-core             | Draft only; staging signing mode only     |
| Emit real rows and a real case ledger; resolved model ids; time-out classification                             | j-rig-skill-binary-eval      | E2                                        |
| Second-emitter adapter validated on one real run                                                               | j-rig-skill-binary-eval      | E3, inside the approved validation budget |
| Independent recomputation of signed statistics                                                                 | intent-audit-harness         | E4                                        |
| Policy: unknown code, over-limit row and missing ledger are not-pass; suite role from policy; signer allowlist | intent-rollout-gate          | E5, E7                                    |
| Annotator consent form, pseudonym and salting rules for judge cards                                            | intent-eval-lab (method 130) | Before any judge card is signed           |
| Assemble the review package and present it to the owner                                                        | intent-eval-lab              | E1 to E14                                 |

## 12. Declaration

The owner set the direction in § 2 on 2026-12-16 and has not yet ruled on the recommendations in § 6 or the criteria in § 9. No delegate signed on the owner's behalf. Engineering proceeds on the recommendations as a draft baseline because every one of them is reversible until the first production signature, and that signature is reserved.

The owner rules on this record when the review package is presented. Until then no new or amended predicate definition is signed with a production key or written to the production transparency log.

## 13. References

- Core RFC 017, validation report 018, draft schema 018a and fixtures 018b: `intent-eval-core`, `000-docs/`.
- [064](./064-AT-DECR-evidence-bundle-predicate-compatibility-policy-2026-06-12.md): predicate compatibility policy.
- [085](./085-AT-DECR-isedc-kernel-onewaydoor-correction-2026-06-17.md) and [086](./086-AT-DECR-dr-082-erratum-skill-refiner-pass-v1-freeze-and-amend-2026-06-18.md): when a predicate freezes.
- [128](./128-AT-DECR-platform-direction-trust-layer-and-rigor-2026-12-12.md): platform direction; D5 sets one contract door.
- [129](./129-AT-STND-statistical-evidence-method-2026-12-12.md), [130](./130-AT-STND-judge-validity-method-2026-12-12.md), [131](./131-AT-STND-task-validity-and-held-out-split-method-2026-12-12.md): the methods the contract carries.
- [004](./004-AT-DECR-isedc-council-record-2026-05-10.md): the council pattern this record follows.
- Session log: the structured record of this council (session `2026-12-16-evidence-contract-vnext`, every seat position in full) is held by the maintainer outside the repository. This document is generated from it.
