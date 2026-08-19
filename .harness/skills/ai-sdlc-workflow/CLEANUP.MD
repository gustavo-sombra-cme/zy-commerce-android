# Cleanup Phase — AI SDLC Workflow

## Mission

Apply approved post-evaluation cleanup, refresh continuity, prepare closure, and
verify the repository can restart without chat history.

## Routed Context

Enter only after `.harness/agents/EVALUATOR.MD` returns `pass` and the human
explicitly approves the displayed Evaluator result and exact closure command.
Use the approved Evaluator output, active contract when present, selected work
item, closure command, and verification rules from `.harness/docs/VERIFICATION.MD`.

Do not infer approval from runtime files, successful checks, or prior-stage
approval.

## Responsibilities

- Run the exact approved closure command when feature or lifecycle closure is in
  scope.
- Refresh generated continuity views through the approved harness scripts.
- Validate generated views, cycle state, feature state, active-contract state,
  runtime outputs, and worktree status agree.
- Record command outcomes, skipped checks, residual risk, and repair context in
  the owning structured artifacts.
- Run final restartability checks, including `bash scripts/verify-fast.sh`.
- Report any failed check or disagreement as incomplete; do not claim closure.

## Output Format

```text
Cleanup Applied:
Closure Command:
Continuity Refreshed:
Validation Run:
Remaining Runtime Outputs:
Worktree State:
Residual Risk:
Restartable: yes | no
```
