# Evaluator Rubric — ZY-Commerce Android

## Purpose

Use this rubric when evaluating whether a feature or harness task is truly
complete. This is an Android-specific scoring guide, not a replacement for
story evidence in `feature_list.json` or active state in
`.harness/cycle_state.json`.

Last updated: 2026-07-29

## Scoring Model

Use a 1-5 scale:

- 1 = failing or missing
- 2 = partial and risky
- 3 = acceptable with visible gaps
- 4 = strong with minor residual risk
- 5 = complete, verified, and restartable

## Evaluation Criteria

| Criterion | What To Check |
|-----------|---------------|
| Scope Control | Only the selected story or harness task changed; dependencies respected |
| Build And Static Checks | Relevant Gradle checks pass; lint and compile state are clean enough for the selected work |
| Architecture Boundaries | Presentation, Domain, Data, and Core responsibilities remain intact |
| Backend Contract Confidence | Retrofit/API assumptions match the known backend contract or are explicitly recorded as uncertain |
| Error Mapping Quality | Validation, conflict, auth, and unknown failures are handled intentionally |
| Test Depth | Tests were added or updated at the closest useful level |
| User-Facing Behavior | Screens, state, effects, and protected-action gating behave as expected |
| Session Persistence Readiness | Session and token handling remain aligned with current architecture expectations |
| Documentation Alignment | Product, architecture, reliability, and harness docs still match the implementation |
| Evidence Quality | Structured feature/cycle state records what ran, failed, or was skipped; generated views agree |
| Restartability | The next session can restart from `AGENTS.MD` and `./init.sh` without guessing |
| Harness Completeness | Required harness artifacts exist and remain coherent |

## Current Baseline Snapshot

As of 2026-07-29:

- `ST-01` through `ST-05` are complete with structured evidence.
- `ST-06` Browse product catalog is the next dependency-eligible feature.
- Catalog and product-admin modules still contain placeholders.
- Manual backend/emulator smoke for sign-in, sign-in failure states, session restoration, automated Android UI regression, and backend contract replay are not yet complete.

## Current Repository Assessment

| Criterion | Score | Notes |
|-----------|-------|-------|
| Scope Control | 4 | Strong feature list and harness discipline; required-file ownership now routes through `.harness/harness_manifest.json` |
| Build And Static Checks | 4 | Standard Gradle verification path exists through `./init.sh` |
| Architecture Boundaries | 4 | Clean Architecture rules are explicit; some modules are still placeholders |
| Backend Contract Confidence | 3 | Auth contract is partially exercised; broader catalog confidence and backend/device smoke are still future work |
| Error Mapping Quality | 4 | Registration, duplicate-email, sign-in failure, and session-restore error handling are intentionally handled |
| Test Depth | 4 | Domain, repository, ViewModel, login error, and session-restore coverage exist for the current auth slice |
| User-Facing Behavior | 3 | Registration, sign-in, sign-in failure, and profile paths are present; broader catalog UX is still incomplete |
| Session Persistence Readiness | 4 | Secure persisted session restore exists and cleanup checks detect session artifacts after sign-in completion; backend/device smoke and invalid-token recovery paths still need deeper coverage |
| Documentation Alignment | 4 | Product, architecture, reliability, and harness docs are present and better scoped |
| Evidence Quality | 4 | `feature_list.json` has structured checks, skips, and residual risk for completed stories |
| Restartability | 4 | Canonical cycle state and generated Progress/Handoff views remove restart-state drift |
| Harness Completeness | 4 | State validation, dependency-aware selection, manifest checks, durable contracts, and approved closure are wired; runtime-aware checks can still deepen |

## Overall Baseline

Current baseline: **4.0 / 5**

Interpretation:

- The harness is solid and clearly above a minimal setup.
- The biggest remaining quality gaps are backend/device smoke coverage, broader catalog confidence, and runtime-aware verification depth.

## Snapshot Rule

This rubric may include a dated repository assessment. `feature_list.json`
remains canonical for feature status/evidence and `.harness/cycle_state.json`
for active workflow state. Update this snapshot after significant feature,
verification, or harness changes.
