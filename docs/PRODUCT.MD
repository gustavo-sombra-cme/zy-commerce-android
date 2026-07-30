# PRODUCT — ZY-Commerce Android App (MVP)

## Purpose

This document owns product intent, users, MVP capabilities, and product
boundaries. It does not own story wording, delivery order, implementation
status, technical design, or completion evidence.

## Product Outcome

ZY-Commerce Android gives users a mobile entry point to the existing
ZY-Commerce platform. The MVP validates Android delivery and backend
integration through three connected capabilities:

- account access
- public catalog discovery
- authenticated product administration

It is a product-foundation slice, not a complete commerce application.

## Users And Access

| User | Product access |
|---|---|
| Visitor | Register, browse/search/filter/page through products, view product details, and enter sign-in when attempting a protected action |
| Authenticated user | Use all visitor capabilities, view the current basic profile, and create, update, or deactivate products |

The current profile contains only the user identifier and email address.

## MVP Capabilities

### Account Access

- Register with email and password.
- Sign in and restore a valid persisted session.
- Explain duplicate registration, invalid credentials, and inactive-account
  failures clearly.
- Retrieve the current signed-in user's basic profile.

### Catalog Discovery

- Browse without authentication.
- Search by SKU or product name.
- Filter by active status.
- Load additional result pages.
- View supported product details.

Supported product detail fields are identifier, SKU, name, optional
description, active status, creation time, and last-update time when available.

### Product Administration

- Create, update, and deactivate products.
- Require authentication for every product write.

## Product Assumptions

- Any authenticated user can currently manage products because the backend has
  no role model.
- Session expiration may require sign-in again because refresh tokens are out
  of scope.
- The mobile product follows current backend behavior rather than anticipated
  future commerce or administration policy.

Normative business-rule detail lives in
`requirements/mvp_requirements_ecommerce.md`.

## Product Boundaries

The current MVP excludes:

- roles and permissions
- refresh-token orchestration
- customer profile data beyond basic identity
- shopping cart, checkout, orders, payments, and shipping
- inventory, pricing, images, categories, reviews, and stock
- product reactivation

These capabilities require an explicit product-scope change before entering a
story or technical plan.

## Success Criteria

The MVP succeeds when visitors can access account and catalog flows,
authenticated users can identify themselves and manage products, protected
actions fail safely for visitors, and the app remains a stable base for later
commerce work.

## Authority Map

| Question | Authority |
|---|---|
| Product intent, users, capabilities, or boundaries | this file |
| Normative business and access rules | `requirements/mvp_requirements_ecommerce.md` |
| Story narrative and Gherkin acceptance intent | `requirements/ecommerce-android-plan.md` |
| Story order, priority, dependencies, execution status, completion criteria, or evidence | `feature_list.json` |
| Technical architecture and implementation patterns | `docs/ARCHITECTURE.MD` |

When these authorities disagree, use the owner of the concern and report the
other content as stale.
