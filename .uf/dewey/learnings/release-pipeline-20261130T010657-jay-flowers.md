---
tag: release-pipeline
author: jay-flowers
category: gotcha
created_at: 2026-11-30T01:06:57Z
identity: release-pipeline-20261130T010657-jay-flowers
tier: draft
as_of: "replicator@153c41ccb2946db553dec66063fe792de3b6436f"
---

Dropping a secret from a reusable-workflow caller is safe only against the callee version actually pinned. The contract has three independent surfaces: (1) `on.workflow_call.secrets.<NAME>.required` — `false` means omission passes workflow validation; (2) the callee's own settings/triplet gate — omitting a secret is safe only if that secret is NOT in the gate set, otherwise a "pass all or none" check sees a partial set; (3) the runtime fallback — the callee must derive the value from another input, or the step silently degrades. Verify all three against the pinned SHA (e.g. `gh api "repos/<owner>/<repo>/contents/.github/workflows/<file>?ref=<sha>"`), not against the tag or `main`. Example: `jflowers/ship` v0.10.0 declares `MACOS_SIGN_IDENTITY` `required: false` and its settings gate covers only five secrets, so a five-secret caller yields signed artifacts with the identity derived from the `.p12`.
