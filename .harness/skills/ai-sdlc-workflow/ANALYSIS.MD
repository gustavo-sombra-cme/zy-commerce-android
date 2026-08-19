# Analysis Phase — AI SDLC Workflow

## Mission

Understand and classify one requested Task, Bug, User Story, Tech Story,
feature, or harness task before planning or implementation. Protect source of
truth, dependency order, acceptance intent, and restartability.

## Routed Context

Complete the root Startup Router, then identify the durable source of truth for
the work item:

- feature metadata, order, dependencies, status, and evidence in
  `feature_list.json`
- active lifecycle state in `.harness/cycle_state.json`
- generated continuity in `.harness/docs/PROGRESS.MD` and
  `.harness/docs/SESSION_HANDOFF.MD`
- explicit user request or approved harness-maintenance scope

For selected features, prefer `ruby scripts/harness-context.rb feature <ID>` to
load only that feature and its dependencies. Load product, requirements,
architecture, testing, backend, reliability, setup, or verification authorities
only when their concern is active.

## Responsibilities

- Classify the work item type and confirm it is eligible to start or resume.
- Identify the authoritative source of truth and any stale secondary artifact.
- Extract acceptance criteria, completion criteria, dependencies, and blockers.
- Identify affected modules, harness artifacts, scripts, or documents at a high
  level without preloading implementation details.
- Surface risks involving auth/session, backend contracts, architecture,
  cross-module behavior, manual smoke evidence, lifecycle state, or generated
  views.
- Stop on material disagreement between durable state, continuity views, runtime
  outputs, source documents, and the worktree.

## Output Format

```text
Work Item:
Type:
Source Of Truth:
Current State:
Acceptance / Completion Criteria:
Dependencies:
Likely Impact:
Risks:
Blockers:
Recommended Next Phase: Planning | Breakdown | Coding | Reviewer | Evaluator | Cleanup | blocked
```
