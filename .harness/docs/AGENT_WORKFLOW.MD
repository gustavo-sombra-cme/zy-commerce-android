# Agent Workflow — ZY-Commerce Android

## Purpose

This file defines the workflow state machine and artifact ownership. Role
behavior, output formats, and lifecycle context routing for SDLC work live in
`.harness/skills/ai-sdlc-workflow/`. `AGENTS.MD` owns only repository-wide
startup safety and source authority routing.

Every Task, Bug, User Story, Tech Story, feature, and harness-task work item
must use the full Analysis → Planning → Breakdown → Coding → Reviewer →
Evaluator → Cleanup cycle. Small size, low risk, explicit scope, limited
ambiguity, low code-quality risk, or limited blast radius never authorizes a
single-agent shortcut or skipped role separation for those work items.

## State Machine

| Phase | Required durable state | Exit gate |
|---|---|---|
| `planning` | selected eligible item; Analysis, Planning, and Breakdown context | displayed plan receives explicit approval |
| `awaiting_plan_approval` | displayed Planning output | approve, revise, or block |
| `implementing` | approved plan, breakdown, or active contract | displayed Coding output receives explicit approval |
| `awaiting_implementation_approval` | displayed Coding output | approve, revise, or block |
| `reviewing` | approved plan and implementation; exact diff | findings resolved or accepted; displayed review receives explicit approval |
| `awaiting_review_approval` | displayed Reviewer output | approve, revise, or block |
| `evaluating` | all approved upstream outputs; current evidence | Evaluator returns `pass` |
| `awaiting_closure_approval` | displayed Evaluator pass and exact closure command | human explicitly approves Cleanup/closure |
| `blocked` | blocker and repair context recorded | blocker is resolved and the prior valid phase resumes |
| `idle` | no active item or stale runtime output | an eligible item is explicitly selected |

Approval is a human event. Runtime-file presence, a successful command, or a
phase value never implies approval.

## Artifact Ownership

| Concern | Canonical artifact |
|---|---|
| Feature definitions, order, dependencies, status, completion evidence | `feature_list.json` |
| Active item, phase, iteration, approvals, progress delta, checks, blockers | `.harness/cycle_state.json` |
| Human-readable active progress and restart note | generated `PROGRESS.MD` and `SESSION_HANDOFF.MD` |
| Scope contract when durable scope/evidence tracking is required | `.harness/docs/ACTIVE_FEATURE_CONTRACT.MD` |
| Temporary stage handoffs | `.harness/agent_outputs/{planner,implementer,reviewer,evaluator}.md` |
| Harness design evolution | `.harness/docs/HISTORY.MD` |

Do not hand-edit generated views. After a durable state change, run:

```text
ruby scripts/harness-context.rb render
ruby scripts/harness-context.rb validate
```

Render feature completion history on demand with:

```text
ruby scripts/harness-context.rb history [FEATURE_ID]
```

## Stage Rules

- Load only the current skill phase or gate prompt and the context routed by
  `.harness/skills/ai-sdlc-workflow/SKILL.MD`.
- Display the current role output before requesting the next approval.
- Record an explicit approval in cycle state only after it occurs.
- Keep one active item. A feature may start only when all dependencies are
  `done`; sprint order breaks ties between eligible planned features.
- Use an active feature contract when scope or proof must survive runtime
  output cleanup.
- A failed required check blocks evaluation. A skipped check needs a reason and
  residual-risk assessment.

## Closure

After an Evaluator `pass` and explicit closure approval, run:

```text
scripts/close-cycle.sh --approved --feature <ID> \
  --summary "<completion summary>" \
  --verification "<command or evidence>" \
  --skipped-check "<check — reason>" \
  --note "<residual risk>"
```

Closure marks the feature done, writes structured completion evidence, resets
cycle state to `idle`, regenerates Progress and Handoff, and clears runtime role
outputs. It does not append feature data to `HISTORY.MD`.

Run `bash scripts/verify-fast.sh` after closure. Any state disagreement or
failed check leaves the cycle incomplete.
