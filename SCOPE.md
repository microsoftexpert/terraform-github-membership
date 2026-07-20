# SCOPE — terraform-github-membership

Single-resource module governing one user's membership in a GitHub organization.
Organization-scope (Org Governance family); consumes no repository.

## In-scope resource

| Resource | Name | Role |
|---|---|---|
| `github_membership` | `this` | Adds/invites one user to the org and sets their `member`/`admin` role; controls destroy behaviour via `downgrade_on_destroy`. |

## Out-of-scope (consumed by reference / owned elsewhere)

- **Target organization** — supplied by the provider (`owner` / `GITHUB_OWNER`), never a module variable. It forms the `<organization>` half of the membership `id`.
- **Teams, repositories, collaborator grants** — owned by `terraform-github-team`, `terraform-github-repository`, `terraform-github-repository-collaborators`. This module only asserts org membership; it consumes nothing from them.
- **Org-wide settings** (2FA requirement, default member permission) — owned by `terraform-github-organization-settings`.

## Emits

| Output | Description | Typically consumed by |
|---|---|---|
| `id` | Membership ID, composed `<organization>:<username>`. Primary reference and import ID. | Governance audits, `for_each` keys |
| `username` | The managed GitHub login. | `terraform-github-team`, `terraform-github-repository-collaborators` |
| `role` | Org role in effect (`member` / `admin`). | Reporting / owner-vs-member conditional logic |
| `etag` | ETag of the membership object. | Drift / change-tracking tooling |

## Required token scopes / GitHub App permissions

| Scope / Permission | Required for | Notes |
|---|---|---|
| Classic PAT: **`admin:org`** | Creating, updating, and removing organization memberships and invitations | Mandatory — org membership is an org-admin operation |
| Classic PAT: `read:org` | Reading current membership/role state during refresh | Implicitly covered by `admin:org` |
| Fine-grained / GitHub App: **Organization → Members: Read & write** | Managing members and invitations declaratively | Token/app must be installed on (and authorized for) the target org |
| Fine-grained / GitHub App: Organization → Administration: Read | Resolving org context for the membership `id` | Read is sufficient |

> ⚠️ **WARNING — org-admin authority required.** This module performs organization-owner-level operations. The provider identity must be an **organization owner** (or a GitHub App granted org **Members: Read & write**). A token holding only `repo` (or repo-scoped fine-grained permissions) will fail with **403 / "Must have admin rights to Organization"**. Granting `role = "admin"` provisions a GitHub **Owner** — the highest-privilege org identity — and should be a reviewed, deliberate change.

## GitHub Prerequisites

- **Plan/edition:** Works on **Free, Team, and Enterprise Cloud** organizations. No Enterprise-only features used by this module.
- **Org settings:** None must be pre-enabled. Note that an org-level **base permission** and **require-2FA** policy (owned by `terraform-github-organization-settings`) apply on top of every membership; an invited user may be blocked from accepting until they satisfy a 2FA requirement.
- **Invitation flow:** Applying sends an invitation; membership reports `state = pending` until the user accepts (human action) and then `active`. This is expected, not drift.
- **API rate limits:** Bulk `for_each` rosters can trip GitHub **secondary (abuse) rate limits** when many invitations fire in one apply. Batch large onboardings or rely on the provider's back-off/retry.

## Provider gotchas (from authoring)

- **`id` = `<organization>:<username>`** (colon-joined), e.g. `FinancialPartners:octocat`. This is also the **import ID**: `terraform import github_membership.this <org>:<username>`.
- **`username` is the resource key but is NOT ForceNew.** Changing it updates (re-targets) the resource — the previously managed user is left in the org. One user per instance; scale with `for_each`.
- **`role` is in-place mutable** — `member` ↔ `admin` flips without re-inviting.
- **No `node_id` / `repo_id` / `slug`** — `github_membership` exposes only `id`, `username`, `role`, `etag`, and read-only `state` (`active`/`pending`). No tags, no timeouts.
- **Authoritative for one user only** — does not own or prune the full org roster.
- **`downgrade_on_destroy`** flips destroy from "remove user / cancel invite" (false, default) to "keep user, downgrade to member" (true).
