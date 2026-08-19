# AI SDLC Workflow Skill — ZY-Commerce Android

## Purpose

Orchestrate lifecycle work for Task, Bug, User Story, Tech Story, feature, and
harness-task items. This skill owns SDLC context routing and phase progression;
`AGENTS.MD` remains the repository-wide startup and source-authority router.

## Startup

1. Complete the `AGENTS.MD` Startup Router and required pre-edit verification.
2. Classify the requested work item and reconcile it with durable state,
   dependencies, continuity views, runtime outputs, and worktree ownership.
3. Load only the current phase file or quality-gate prompt. Do not preload future
   phases or infer approval from runtime-file presence.
4. Load additional authorities only through the `AGENTS.MD` Source Router when a
   concrete phase concern requires them.

## Workflow

| Order | Phase or gate | Canonical file | Exit |
|---|---|---|---|
| 1 | Analysis | `.harness/skills/ai-sdlc-workflow/ANALYSIS.MD` | work item, source of truth, acceptance, dependencies, risks, and blockers are understood |
| 2 | Planning | `.harness/skills/ai-sdlc-workflow/PLANNING.MD` | displayed plan receives explicit approval |
| 3 | Breakdown | `.harness/skills/ai-sdlc-workflow/BREAKDOWN.MD` | implementation pass structure is clear |
| 4 | Coding | `.harness/skills/ai-sdlc-workflow/CODING.MD` | displayed coding handoff receives explicit approval |
| 5 | Reviewer gate | `.harness/agents/REVIEWER.MD` | findings are addressed or accepted and review receives explicit approval |
| 6 | Evaluator gate | `.harness/agents/EVALUATOR.MD` | Evaluator returns `pass` and closure command receives explicit approval |
| 7 | Cleanup | `.harness/skills/ai-sdlc-workflow/CLEANUP.MD` | closure is applied, continuity is refreshed, and restartability is verified |

Reviewer and Evaluator remain explicit gates. Do not rename, delete, bypass, or
collapse them into this skill.

## Phase Selection

- If no item is selected, start with Analysis.
- If scope is understood but not approved, continue with Planning and, when
  needed, Breakdown.
- If a plan or active contract is approved, continue with Coding.
- If coding output is approved, enter Reviewer.
- If review output is approved, enter Evaluator.
- If Evaluator passed and the exact closure command is approved, run Cleanup.

A requested later phase does not bypass missing approvals, dependency checks,
required artifacts, or current evidence.

## Compatibility

Legacy `.harness/agents/PLANNER.MD` and `.harness/agents/IMPLEMENTER.MD` files
are compatibility wrappers. Canonical planning and coding guidance lives in this
skill.
