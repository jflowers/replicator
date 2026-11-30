---
tag: release-pipeline
author: jay-flowers
category: pattern
created_at: 2026-11-30T01:06:58Z
identity: release-pipeline-20261130T010658-jay-flowers
tier: draft
as_of: "replicator@153c41ccb2946db553dec66063fe792de3b6436f"
---

Release-pipeline contract changes cannot be caught by CI when the workflow is `workflow_dispatch`-only, so documentation is the only place the contract is checked — and it is checked by humans only. A caller-side secret change MUST land with the matching AGENTS.md and workflow-header edit in the same PR, because the constitution's Documentation Gate is the sole gate on that path. Grep the repo for the old count/name (e.g. `all six MACOS`, the removed secret name) to find every stale reference; the header comment and the runbook prose usually diverge independently because one names the secrets and the other names a count.
