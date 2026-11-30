---
tag: release-pipeline
author: jay-flowers
category: pattern
created_at: 2026-11-30T00:51:54Z
identity: release-pipeline-20261130T005154-jay-flowers
tier: draft
as_of: "replicator@c96e21f4cffdf7a4afdff2a73593e1254785879a"
---

Migrating release secrets from repository scope to organization scope (org secrets shared across dewey/gaze/replicator, mapped by name because `secrets: inherit` does not cross owners) makes the release depend on an out-of-repo grant: an org secret not granted to the repository resolves to an empty string and the fail-closed settings gate aborts at dispatch. Deleting the repository copy afterward is irreversible, so a revert cannot restore the old behavior. Operational readiness for such a PR includes confirming each org secret's repository access before merge, performing the first release promptly, and documenting the org-secret dependency plus the recovery step (re-create the secret from the `.p12`) in the release runbook.
