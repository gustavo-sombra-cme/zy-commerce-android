# Breakdown Phase — AI SDLC Workflow

## Mission

Convert an approved plan or clearly bounded task into implementation units with
dependencies, effort, and pass structure. Use this phase when work needs more
granularity than a single direct coding pass.

## Routed Context

Use the approved Planning output, selected work item, dependencies, and active
contract when present. Inspect only the files, modules, scripts, tests, or docs
needed to split the work safely. Load additional authorities through the
`AGENTS.MD` Source Router only when a concrete breakdown decision requires them.

## Responsibilities

- Split work into ordered tasks with dependency relationships.
- Estimate complexity and effort at a practical level: small, medium, large, or
  blocked.
- Decide whether one implementation pass is sufficient or multiple Coding passes
  are safer.
- Identify which tasks require tests, docs, generated-view refresh, backend
  smoke evidence, or manual verification.
- Preserve approved scope and avoid adding neighboring work.
- Surface blockers that should return to Planning instead of moving to Coding.

## Output Format

```text
Work Item:
Implementation Passes:
Task Breakdown:
Dependencies:
Complexity / Effort:
Verification Mapping:
Documentation / State Updates:
Risks / Blockers:
Ready For Coding: yes | no
```
