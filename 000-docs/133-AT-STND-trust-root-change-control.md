# 133 · AT · STND — Trust-root change control: two-party approval for what defines "trusted"

| Field         | Value                                                                                                                                                                                                                                                                          |
| ------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Date**      | 2026-12-16                                                                                                                                                                                                                                                                     |
| **Status**    | **ADOPTED DIRECTION, NOT YET IN FORCE.** The owner approved independent two-party control over trust-root changes on 2026-12-16. The rule in § 3 takes effect in a repository only when the activation conditions in § 6 are met there. Until then § 8 describes what applies. |
| **Authority** | Owner decision of 2026-12-16; [audit 114](./114-RA-AUDT-labs-adversarial-audit-2026-09.md) finding F15; [DR-128](./128-AT-DECR-platform-direction-trust-layer-and-rigor-2026-12-12.md)                                                                                         |
| **Beads**     | `bd_000-projects-nyfw2.8.3`; parent `bd_000-projects-nyfw2.8`                                                                                                                                                                                                                  |

The key words MUST, MUST NOT, SHOULD and MAY are used as in RFC 2119.

## 1. Purpose

The platform signs evidence without long-lived keys. The signer's identity is a workflow file at
a repository and ref, recorded in a public transparency log. That removes key custody as a risk
and puts repository change control in its place: whoever can change the signing workflow, or the
list of identities a verifier accepts, can change what counts as trusted.

Audit 114 (F15) found that one person can make such a change alone. This standard sets the rule
that closes that finding, the mechanisms that enforce it, and the conditions under which it is
switched on. It is written before activation on purpose: a control that needs a second person
cannot be enabled before that person exists, and enabling it carelessly can lock the maintainers
out of their own repositories.

## 2. What the trust root is

A path is part of the trust root when a change to it can alter who may sign, what a verifier
accepts, or whether this standard is enforced. Each platform repository lists its own paths in
its `CODEOWNERS` file under a `trust root` heading. The classes are:

| Class                      | What it covers                                                                                                                                                                                                                         |
| -------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **T1 Signing identity**    | Every workflow that requests an identity token to sign or attest evidence, a release or a package, and every reusable workflow or composite action those workflows call from the same repository.                                      |
| **T2 Verification policy** | Every file a verifier reads to decide which signer identities, issuers, transparency logs or keys it accepts, including pinned-identity allowlists and the workflows that run verification before a release decision or a publication. |
| **T3 Release authority**   | Workflows that publish packages or move release tags, and the policy files a release decision reads.                                                                                                                                   |
| **T4 The control itself**  | `CODEOWNERS`, and the repository settings listed in § 4: branch and tag rules, signing environments and their reviewers.                                                                                                               |

Hash manifests, dependency lockfiles and ordinary CI workflows are **not** trust-root paths. They
change in most pull requests, and placing them under this rule would train reviewers to approve
without reading. A change to a T1–T4 path is still caught when it rides along with one of them,
because the rule applies to the path, not to the pull request's stated purpose.

## 3. The rule

1. A change to a trust-root path MUST be approved by an authorized human other than its author
   before it reaches the default branch or a release tag.
2. The approval MUST be given on the final content. A push after approval voids it.
3. An approval MUST NOT be given by the author, by an account the author controls, or by an
   automated account. A change proposed by an automated agent counts as authored by the human
   whose account or instruction produced it.
4. Administrators are bound by the rule. No account is exempt in normal operation.
5. A signing job that produces production evidence MUST run only from the default branch or a
   release tag, and MUST be released by a reviewer who did not trigger it.
6. A change to repository settings in class T4 MUST be proposed in writing (an issue or pull
   request that states the before and after), approved by the second party there, and applied
   only after that approval. Settings have no pull request of their own, so the written proposal
   is the record.

"Authorized human" means a person the owner has designated in writing for this role, who holds
their own account with two-factor authentication and has accepted access to the repository.

## 4. Mechanisms

The rule is enforced by the hosting platform's own controls, not by convention:

- **Path ownership.** `CODEOWNERS` names at least two authorized humans for every trust-root
  path. The catch-all owner line does not cover trust-root paths with a single owner.
- **Required code-owner review** on the default branch, with stale approvals dismissed on a new
  push and approval of the most recent push required. Review is required for trust-root paths
  only, so routine work is not slowed.
- **Rules apply to administrators**, with no bypass list in normal operation.
- **Release tags are protected**: creation and movement of release tags is restricted to the
  release workflow or to the authorized humans.
- **Signing environments** restrict deployment to the default branch and release tags, require a
  reviewer, and prevent the triggering actor from reviewing their own run.
- **Detection.** A scheduled, read-only check compares the live settings with the documented
  ones and reports any difference. Detection does not replace prevention; it bounds how long a
  silent change to the settings can last.

## 5. Break-glass

A security fix or an outage can need a trust-root change when the second party is unreachable.
Break-glass is allowed under all of these conditions:

1. The author opens a public issue first, stating what will change and why it cannot wait.
2. The bypass is the narrowest one that works, and is removed as soon as the change lands.
3. The second party reviews the change after the fact, within five working days, and records the
   result on the issue. A change the second party rejects is reverted.
4. Evidence signed between the bypass and the review is listed on the issue, so a consumer can
   decide whether to rely on it.

A break-glass event with no issue is a violation of this standard, whatever its motive.

## 6. Activation conditions

The rule is switched on in a repository only when every condition holds. Each is checked and
recorded, not assumed:

1. A second authorized human is designated in writing by the owner.
2. That person's account has two-factor authentication, has accepted access, and can approve a
   pull request in the repository (shown by a test approval).
3. Both people can each recover the repository if the other is unavailable: the lockout case has
   been walked through, including who can change the rules and how.
4. The full configuration has been applied to a scratch repository first and exercised: an
   author cannot approve their own trust-root change; a second-party approval admits it; a push
   after approval voids it; a change to a non-trust-root path is unaffected; an administrator is
   bound.
5. Automation that legitimately touches trust-root paths (dependency updates to pinned signing
   actions, release tooling) has a documented route to second-party approval.

## 7. Activation order

Controls are enabled from least to most able to cause a lockout, with a check after each:

1. Restrict signing environments to the default branch and release tags. This needs no second
   person and cannot lock anyone out of the repository.
2. Add the `trust root` block to `CODEOWNERS` naming both people. On its own this changes
   nothing; it takes effect with the next step.
3. Require code-owner review for trust-root paths, with administrator bypass still allowed, and
   run for a soak period in which every trust-root change is approved by the second party in
   practice.
4. Remove the administrator bypass, and enable self-review prevention on signing environments.
5. Turn on the scheduled settings check.

Steps 2 to 5 MUST NOT be taken before the conditions in § 6 hold.

## 8. What applies until activation

Until a repository activates this standard, change control over its trust root is single-party,
as audit 114 reported. The following are in force today and are not a substitute for a second
party:

- every change reaches the default branch through a pull request that passes required checks;
- signing actions and tools are pinned to exact commits and versions, and a check fails a pull
  request that loosens a pin;
- workflows are listed in a hash manifest, so a change to one is visible in review;
- signed evidence is recorded in a public transparency log, so a change of signer identity is
  detectable after the fact by anyone who compares identities.

Consumers who need two-party assurance SHOULD treat evidence as single-party-controlled until a
repository states, in its `SECURITY.md`, that this standard is in force there and since when.

## 9. Records

Activation in each repository is recorded in that repository's `SECURITY.md` (date, standard
version) and in the platform's decision records. A designation or removal of an authorized human
is recorded the same way. This standard is versioned `iep-trust-root/1`; a change to § 3 is a new
version.
