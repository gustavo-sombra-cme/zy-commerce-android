# Android Technical Design — Compatibility Route

Status: superseded as a content owner.

This legacy path remains so external references do not break. Its former
content duplicated `docs/ARCHITECTURE.MD`, while its testing section duplicated
older test guidance.

## Read The Owning Source

| Concern | Authority |
|---|---|
| Stack, modules, layering, persistence, API, and UI patterns | `docs/ARCHITECTURE.MD` |
| Test-layer ownership and coverage expectations | `.harness/docs/TESTING_STRATEGY.MD` |
| Commands, evidence, skips, and failure reporting | `.harness/docs/VERIFICATION.MD` |
| Runtime reliability, session, cache, and network risks | `docs/RELIABILITY.MD` |
| Product intent and MVP boundaries | `docs/PRODUCT.MD` |
| Normative business and access rules | `requirements/mvp_requirements_ecommerce.md` |
| Story narrative and Gherkin acceptance intent | `requirements/ecommerce-android-plan.md` |
| Story order, dependencies, status, completion criteria, and proof | `feature_list.json` |

## Change Rule

Update the authority that owns the concern. Do not copy its content back into
this file. Read this routing note only when a tool or external link reaches the
legacy path; otherwise route directly through `AGENTS.MD`.
