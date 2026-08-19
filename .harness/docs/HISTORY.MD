# Harness History

This file records durable changes to harness design and operating policy. It is
not feature history.

Feature status and structured completion evidence live in `feature_list.json`.
Render all feature completions, or one feature, without loading this file:

```text
ruby scripts/harness-context.rb history
ruby scripts/harness-context.rb history ST-05
```

Entries are newest first. Keep only the decision, why it matters, and any
migration consequence; implementation detail belongs in the changed artifact.
The full pre-normalization mixed archive remains recoverable at
`63cf291d7b686cc743fdb8f1fb411ed1ad3cc114:.harness/docs/HISTORY.MD`.

## Harness Decisions

### 2026-08-19 — SDLC Skill Orchestration

- Moved phase/workload-specific routing out of `AGENTS.MD` and into
  `.harness/skills/ai-sdlc-workflow/`.
- Added canonical Analysis, Planning, Breakdown, Coding, and Cleanup phase
  guidance while preserving Reviewer and Evaluator as explicit quality gates.
- Kept legacy Planner and Implementer prompts as compatibility wrappers so
  existing scripts and manifests continue to resolve their paths.

### 2026-07-29 — Structured State And Generated Continuity Views

- Made `feature_list.json` authoritative for feature status and completion
  evidence and `.harness/cycle_state.json` authoritative for the active cycle.
- Converted `PROGRESS.MD` and `SESSION_HANDOFF.MD` into generated projections
  validated by `scripts/harness-context.rb`.
- Reserved this file for harness evolution and removed duplicated feature
  summaries, checks, risks, and next-feature values.
- Reduced `AGENT_WORKFLOW.MD` to the state machine and artifact ownership map;
  role behavior remains in the four role prompts.
- Replaced the duplicated Android technical-design snapshot with a compatibility
  route to the current architecture, testing, verification, and reliability
  owners.
- Separated product intent, normative business rules, Gherkin acceptance,
  execution metadata, and technical design so backlog, sprint, feature, and
  screen inventories are not copied across product documents.
- Advanced `feature_list.json` to schema version 3 with an explicit authority
  map validated by `scripts/harness-context.rb`.

### 2026-06-30 — Follow-Up Reliability And Contract Cleanup

- Kept session-artifact checks active after sign-in completion.
- Added a durable feature-contract template for high-risk work.
- Clarified that session persistence was implemented while manual smoke and
  invalid-token recovery evidence remained explicit risks.

### 2026-06-26 — Evaluator-Owned Closure And Drift Checks

- Added `scripts/close-cycle.sh` as the only human-approved feature closure
  path.
- Added manifest-driven file checks and made cleanup accept an idle cycle.
- Established that the Evaluator may recommend closure but cannot infer human
  approval.

### 2026-06-25 — Harness Ownership And Folder Consolidation

- Kept `AGENTS.MD` as the root router; moved role prompts to
  `.harness/agents/`, operational docs to `.harness/docs/`, and transient role
  outputs to `.harness/agent_outputs/`.
- Split setup, durable decisions, lifecycle reliability, clean-state checks,
  benchmark behavior, and cleanup behavior into concern-specific owners.
- Kept product and architecture authorities under `docs/`.

### 2026-06-24 — Runtime Outputs And Human Approval Gates

- Added ignored per-role runtime output files and required each role to display
  its exact output before requesting approval.
- Required explicit human approval at every role transition and before final
  closure; silence and file presence are never approval.

### 2026-06-23 — Four-Role Workflow And Repository-Local Inputs

- Standardized the workflow on Planner, Implementer, Reviewer, and Evaluator;
  Reviewer owns engineering-quality findings and Evaluator owns completion.
- Moved Android requirements and backend helper scripts into the repository so
  sessions do not depend on parent-folder context.

### 2026-06-22 — Operational Authority Split

- Created dedicated testing-strategy, verification, and local-backend guides.
- Kept test design, command execution/evidence, and environment connectivity as
  separate concerns instead of repeating them across startup documents.

### 2026-06-19 — Initial Harness Foundation

- Established the root router, feature inventory, setup path, progress,
  restart handoff, durable decisions, Gradle bootstrap, and executable
  verification surface.
- The Android scaffold and `ST-01` implementation evidence are preserved in
  `feature_list.json`; they are not duplicated here.
