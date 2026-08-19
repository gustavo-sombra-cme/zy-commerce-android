# Agent Roles — ZY-Commerce Android

This folder contains compatibility role prompts and quality-gate prompts for
Android SDLC work.

Use `.harness/skills/ai-sdlc-workflow/SKILL.MD` as the main entry point for
Task, Bug, User Story, Tech Story, feature, and harness-task lifecycle work. The
skill owns context routing and the canonical Analysis, Planning, Breakdown,
Coding, and Cleanup phase guidance.

Every Task, Bug, User Story, Tech Story, feature, and harness-task work item
must pass through the full lifecycle and explicit Reviewer and Evaluator gates.
The compatibility wrappers in this folder are not standalone shortcuts for work
items.

Roles:

- `PLANNER.MD`: compatibility wrapper for
  `.harness/skills/ai-sdlc-workflow/PLANNING.MD`.
- `IMPLEMENTER.MD`: compatibility wrapper for
  `.harness/skills/ai-sdlc-workflow/CODING.MD`.
- `REVIEWER.MD`: reviews code quality, architecture practices, maintainability, and regression risk.
- `EVALUATOR.MD`: checks scope completion, verification evidence, docs, and restartability before completion.

Operational workflow lives in `.harness/docs/AGENT_WORKFLOW.MD`.
