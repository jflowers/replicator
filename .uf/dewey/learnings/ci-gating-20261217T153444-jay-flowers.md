---
tag: ci-gating
author: jay-flowers
category: gotcha
created_at: 2026-12-17T15:34:44Z
identity: ci-gating-20261217T153444-jay-flowers
tier: draft
as_of: "replicator@165d15a91658f28c5486b072c447468b9ded8812"
---

In replicator, a self-excluding guard pattern (pattern='gh[-_ ]?h''ud' in .github/workflows/name-guard.yml — the literal is split so the workflow file does not match its own git grep) is a load-bearing token that reads as a typo: joining it makes the guard match its own file and fail every subsequent PR, narrowing it silently fails the gate open, and neither regression is caught by make check while internal/workflowtest does not pin the workflow. Two follow-ups travel together: (1) a structural/behavioral pin test in internal/workflowtest asserting the split pattern, the fail-closed script tokens (set -uo pipefail, -i -E flags, PR title/body check, exit "$status"), and the scrubbed state of the pinned workflow files — the package pins every other policy workflow and TestCIGatingWorkflows_AggregateVerdictBehavior shows the bash + t.TempDir behavioral pattern; and (2) an explicit recorded gating decision, because a separate-workflow check cannot join ci-ok's needs and CI OK is the repo's only required check — an un-required guard is advisory, so the very PR that breaks it can merge over its own red check.
