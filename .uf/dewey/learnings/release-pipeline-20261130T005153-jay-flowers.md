---
tag: release-pipeline
author: jay-flowers
category: gotcha
created_at: 2026-11-30T00:51:53Z
identity: release-pipeline-20261130T005153-jay-flowers
tier: draft
as_of: "replicator@c96e21f4cffdf7a4afdff2a73593e1254785879a"
---

A PR that removes a secret mapping passed to a pinned external reusable workflow is not validated by PR CI when the consumer is workflow_dispatch-only. Two independent gates can reject it at dispatch time: the callee's `on.workflow_call.secrets` declaration (`required: true` fails workflow validation when omitted) and the callee's own settings/completeness job (e.g. jflowers/ship's "all six MACOS_* or none; a partial set fails before tagging"). Before merging, verify against the pinned commit that the secret is optional and that the settings gate's required count matches what the caller now passes; bump the pin if the fallback landed later. Release-path changes should also update the repo's runbook (AGENTS.md) so the documented contract does not contradict the caller.
