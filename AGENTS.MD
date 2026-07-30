# AGENTS.MD — ZY-Commerce Android

## Function

This file only routes context and preserves repository-wide gates. Role
responsibilities, checklists, and output formats belong in the current role
prompt. Detailed technical rules belong in their authoritative documents.

`.harness/harness_manifest.json` inventories files for machine checks; it is
not a list of files to load into context.

## Repository Gates

- Work on one eligible feature or harness task at a time.
- Respect dependencies, sprint order, approved scope, and unrelated user work.
- Never infer a workflow phase or human approval from runtime-file presence.
- Stop on material disagreement between durable state, runtime artifacts,
  source documents, and the worktree.
- Completion requires current evidence, Evaluator pass, explicit human
  approval, approved closure, and a restartable repository.

## Startup Router

1. Confirm the repository root and read this file.
2. Inspect `git status --short` and `git log --oneline -5`.
3. Treat the user's request as the requested phase; validate it against durable
   state, required upstream artifacts, and explicit approvals.
4. For feature work or resumption, read:
   - `.harness/docs/SESSION_HANDOFF.MD`
   - `.harness/docs/PROGRESS.MD`
   - `.harness/cycle_state.json`
   - only the selected feature and dependency records, preferably through
     `ruby scripts/harness-context.rb feature <ID>`
5. Read only the validated phase row below. Do not read other role prompts.
6. Before modifying files, run `bash scripts/verify-fast.sh` and reconcile the
   selected feature, dependencies, continuity files, runtime outputs, and
   worktree. Treat warnings or disagreement as blocking.

A requested later phase does not bypass its prerequisites. If phase or
approval state is unclear, do not guess.

## Phase Routes

| Phase | Required context | Add only when triggered |
|---|---|---|
| Planner | `.harness/agents/PLANNER.MD`; selected feature and dependencies; relevant code/module names | Product/story source when scope is unclear; architecture when making a technical choice; backend material when integration affects scope; testing/verification for non-standard proof. Define required evidence categories before approval. |
| Implementer | `.harness/agents/IMPLEMENTER.MD`; approved plan or active contract; selected feature; affected source and nearby tests | Relevant architecture sections; testing strategy before changing tests; verification guide before running or recording checks; setup/backend guide on environment or integration need |
| Reviewer | `.harness/agents/REVIEWER.MD`; approved plan; Implementer output; selected criteria; exact diff and changed files | Architecture, testing, reliability, security, product, or backend sections touched by the diff |
| Evaluator | `.harness/agents/EVALUATOR.MD`; approved upstream outputs; active contract; selected feature; progress; exact diff; rubric; verification guide | Relevant testing and reliability sections; setup/backend material required by a check; closure files only after pass and human approval |
| Harness maintenance | Workflow, manifest, cycle schema, affected prompts/templates/scripts, relevant reliability rules | Clean-state checklist for lifecycle changes; product or architecture only if their semantics change |
| Question or diagnosis | Files directly implicated by the question or observed failure | Phase context only if the answer could change feature or lifecycle state |

Role prompts may add phase-local inputs, but must not redefine the universal
startup sequence or require unrelated source documents.

## Source Router

Load an authority only when its concern is active:

| Concern | Authority |
|---|---|
| Product intent, users, MVP capabilities, or boundaries | `docs/PRODUCT.MD` |
| Normative business, product-data, or access rule | `requirements/mvp_requirements_ecommerce.md` |
| Story narrative or Gherkin acceptance intent | selected story section in `requirements/ecommerce-android-plan.md` |
| Layers, modules, stack, persistence, API, or UI patterns | `docs/ARCHITECTURE.MD` |
| Story order, priority, dependencies, affected screens/endpoints, status, completion criteria, or evidence | selected record in `feature_list.json` |
| Active item, phase, approvals, or blockers | `.harness/cycle_state.json`; Progress and Handoff are generated views |
| Durable technical decision | `.harness/docs/DECISIONS.MD` |
| Backend, emulator, or local network | `.harness/docs/BACKEND_LOCAL.MD` |
| Test design or regression coverage | `.harness/docs/TESTING_STRATEGY.MD` |
| Commands, evidence, failures, or closure checks | `.harness/docs/VERIFICATION.MD` |
| Tooling/bootstrap failure | `.harness/docs/SETUP.MD` |
| Reliability, auth/session, cache, or lifecycle risk | relevant section of `docs/RELIABILITY.MD` |
| Feature completion or regression history | search `feature_list.json` or run `ruby scripts/harness-context.rb history [FEATURE_ID]` |
| Harness design history | `.harness/docs/HISTORY.MD` |

The authority map identifies where to look; it does not make any file a
universal read. When authorities disagree, use the owner of the concern and
report the stale secondary content.

## Context Discipline

- Inspect headings first: `rg -n '^#{1,3} ' <file>`.
- Read the relevant section before expanding to the whole document.
- Search by feature ID, endpoint, module, class, or concern.
- Read only required upstream artifacts; never preload future-stage outputs.
- Expand context only when ambiguity, cross-cutting impact, or a failed check
  creates a concrete need.

## Closure

Record commands, outcomes, skipped checks, and residual risk in the owning
structured artifacts, then regenerate continuity views. Only an approved
Evaluator closure may mark work done. Closure is not complete until feature
state, cycle state, generated views, active contract, and runtime outputs
agree.

Run `bash scripts/verify-fast.sh` after closure.
