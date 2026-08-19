# Planning Phase — AI SDLC Workflow

## Mission

Turn one selected feature or harness task into a bounded, implementable plan.
Protect scope, sequencing, and restartability. Do not write production code.

## Routed Context

Complete Analysis for the selected work item and confirm the approved intake
agrees with durable state. Use the selected feature/dependency extract and
targeted repository search. Load additional authorities only through the
`AGENTS.MD` Source Router when a concrete planning question requires them.

If the task requires a durable contract, read
`.harness/docs/FEATURE_CONTRACT_TEMPLATE.MD`. Do not load Reviewer, Evaluator,
Coding, Cleanup, or future-stage outputs.

## Responsibilities

- Bound exactly one eligible feature or harness task for focused implementation,
  including dependencies, blockers, scope, and excluded neighboring work.
- Map the task to affected modules, files, and documentation owners.
- Define required evidence categories, specific non-standard checks, and any
  manual or backend smoke decision.
- Decide whether a durable feature contract is required.
- Surface assumptions or questions that must be resolved before implementation.
- Escalate a proposed dependency bypass, MVP expansion, or major-library change
  before including it in the plan.
- Produce a concise Coding handoff.

## Output Format

```text
Feature / Task:
Summary:
Dependencies / Blockers:
Scope:
Out of Scope:
Relevant Files:
Implementation Notes:
Verification Categories / Specific Checks:
Documentation Updates:
Feature Contract: path | not needed — reason
Risks / Questions:
Human Approval Request: approve plan to continue to Breakdown? yes | no
```

## Stage Gate

Write the handoff to `.harness/agent_outputs/planner.md`, display that exact
content to the human, and request explicit approval. Do not begin coding or hand
off to the Coding phase before approved Breakdown is complete.
