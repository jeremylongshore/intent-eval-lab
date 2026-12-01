// Offline preflight. Inputs are public, pinned artifacts. No holdout input is accepted.
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { createHash } from "node:crypto";
import { resolve } from "node:path";
import { pathToFileURL } from "node:url";

const args = process.argv.slice(2);
assert.equal(args.length, 2, "Usage: node rehearse.mjs J_RIG_CHECKOUT MARKETPLACE_CHECKOUT");
const [jrig, marketplace] = args.map((arg) => resolve(arg));
const jrigCommit = "04967faaa2e655e28f30952fa20b74feb33cfdad";
const marketplaceCommit = "a9dd5c02a3793412ed35525efd460b399554be13";
const skillPath = "plugins/productivity/intent-labs-pack/skills/audit-tests";
const digest = (bytes) => createHash("sha256").update(bytes).digest("hex");
const git = (root, ...argv) => execFileSync("git", ["-C", root, ...argv]);
assert.equal(git(jrig, "rev-parse", "HEAD").toString().trim(), jrigCommit);
assert.equal(git(jrig, "status", "--porcelain", "--untracked-files=no").length, 0);
const skill = git(marketplace, "show", marketplaceCommit + ":" + skillPath + "/SKILL.md");
const spec = git(marketplace, "show", marketplaceCommit + ":" + skillPath + "/eval-spec.yaml");
assert.equal(digest(skill), "aeb76ce683432ff44c6718db23a75afca65fd5bbd843615788203a98395c2eef");
assert.equal(digest(spec), "903555ec7e0e7d80db9f18076b50b8b9184a2f0a2b438859d15c9f8757428220");
const bytes = git(
  jrig,
  "show",
  "8cda25b26d651479aa4b09095e559edc516f6711:eval-roster/baselines/audit-tests.json",
);
const priorSha256 = digest(bytes);
assert.equal(priorSha256, "d7e663a7b8bdc39be72bcb74a985b8ec40aad6adc5cf9a2e94e9bbe29b4ce9a3");
const [{ predicate }] = JSON.parse(bytes.toString("utf8"));
assert.equal(predicate.commit_sha, marketplaceCommit);
const criteria = predicate.metadata.criteria;
const testCaseCount = new Set(criteria.map((row) => row.test_case_id)).size;
const taxonomic = criteria.find((row) => row.criterion_id === "maps-seven-layer-taxonomy");
const yesVotes = taxonomic.sample_verdicts.filter((vote) => vote === "yes").length;

const built = (pkg) => pathToFileURL(resolve(jrig, "packages", pkg, "dist/index.js")).href;
const { bootstrap, makeSkillDoc } = await import(built("refiner-core"));
const { score, ScoreAdapterError } = await import(built("refiner"));
const doc = makeSkillDoc("audit-tests", skill.toString("utf8"));
const draft = bootstrap(doc, { now: "2026-12-01T00:00:00.000Z" });
assert.ok(draft.items.length > 0 && draft.items.every((item) => item.expectation === undefined));
let runnerCalls = 0;
const runner = {
  async run() {
    runnerCalls++;
    throw new Error("An unreviewed draft reached the evaluator");
  },
};
await assert.rejects(
  score(doc, draft, runner, { skillDir: skillPath, modelTier: "MiniMax-M3", provider: "minimax" }),
  (err) =>
    err instanceof ScoreAdapterError &&
    err.message === "each eval item needs an explicit expected-behavior criterion before scoring",
);
assert.equal(runnerCalls, 0);
console.log(
  JSON.stringify(
    {
      jrig_commit: jrigCommit,
      marketplace_commit: marketplaceCommit,
      public_prior_sha256: priorSha256,
      public_test_cases: testCaseCount,
      public_case_criterion_pairs: criteria.length,
      public_pairs_passed: predicate.metadata.passed,
      taxonomy_yes_votes: yesVotes,
      taxonomy_total_votes: taxonomic.sample_verdicts.length,
      synthetic_draft_items: draft.items.length,
      synthetic_draft_sha256: draft.hash,
      draft_score: "rejected-missing-expectations",
      evaluator_calls: runnerCalls,
    },
    null,
    2,
  ),
);
