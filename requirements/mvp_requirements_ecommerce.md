# ZY-Commerce MVP Business Requirements

## Purpose

This document owns normative business and access rules for the current Android
MVP. Product intent and boundaries live in `docs/PRODUCT.MD`; story scenarios
live in `requirements/ecommerce-android-plan.md`; execution state and
completion evidence live in `feature_list.json`.

## Account Rules

- A visitor may register with email and password.
- Email is unique per account.
- A registered active user may sign in with email and password.
- An inactive user may not sign in.
- An authenticated user may retrieve only their own basic profile.
- The current profile contains the user identifier and email.

## Catalog Rules

- Product reads are public.
- Catalog reads support search by SKU or name, active-status filtering, and
  pagination.
- Product detail contains identifier, SKU, name, optional description, active
  status, creation time, and last-update time when available.

## Product Administration Rules

- Product creation, update, and deactivation require authentication.
- Creation requires a unique SKU and a name; description is optional.
- Update may change only name and description.
- Deactivation is a soft business action; the product is not hard-deleted.
- Product reactivation is not supported in the current MVP.

## Product Data Rules

- SKU and name are required.
- SKU is immutable after creation.
- Description is optional.
- Active status and creation time are retained.
- Last-update time changes when supported product data changes.

## Session And Access Rules

- Protected requests use the authenticated session token.
- Invalid or expired authentication must return the user to a safe signed-out
  state.
- Refresh-token orchestration and role-based authorization are not part of the
  current MVP.

## Change Rule

A business-rule change must update this document and any affected story
acceptance intent. Delivery order, status, dependencies, and evidence must not
be recorded here.
