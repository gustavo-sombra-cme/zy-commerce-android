# AI SDLC Workflow Skill — ZY-Commerce Android

## Purpose

Orchestrate lifecycle work for Task, Bug, User Story, Tech Story, feature, and
harness-task items. This skill owns SDLC context routing and phase progression;
`AGENTS.MD` remains the repository-wide startup and source-authority router.

Every Task, Bug, User Story, Tech Story, feature, and harness-task work item
must use the full Analysis → Planning → Breakdown → Coding → Reviewer →
Evaluator → Cleanup cycle, regardless of size, risk, scope clarity, ambiguity,
code-quality risk, or blast radius. Do not use a single-agent shortcut or
conditional role separation for those work items. Non-work-item questions and
diagnostics may remain outside the lifecycle only when they do not perform or
resume a work item.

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
- After Analysis establishes an eligible work item, continue with Planning.
- After Planning output receives explicit approval, continue with Breakdown.
- After Breakdown is complete and agrees with the approved plan, continue with
  Coding.
- After Coding output receives explicit approval, enter Reviewer.
- After Reviewer output receives explicit approval, enter Evaluator.
- After Evaluator passes and the exact closure command is approved, run Cleanup.

A requested later phase does not bypass missing approvals, dependency checks,
required artifacts, or current evidence.

## Compatibility

Legacy `.harness/agents/PLANNER.MD` and `.harness/agents/IMPLEMENTER.MD` files
are compatibility wrappers. Canonical planning and coding guidance lives in this
skill. Do not use either wrapper as a standalone route for Task, Bug, User
Story, Tech Story, feature, or harness-task work; route those work items through
the mandatory full lifecycle above.
