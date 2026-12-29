---
tag: ci-pinning
author: jay-flowers
category: pattern
created_at: 2026-12-29T22:26:42Z
identity: ci-pinning-20261229T222642-jay-flowers
tier: draft
as_of: "replicator@1f8c19daf99858986e94814aafa05124449e8d20"
---

Partial-group ship pin bumps can be corroborated in-repo: when a Dependabot "ship" group bumps only the lagging pins (others already sit at the target version from an earlier PR), any consumer already pinned to the target commit that runs in the bump PR's own CI — e.g. replicator's scope job running pr-scope.yml at the target commit from the unchanged ci.yml — proves the pinned commit exists and hosts working reusable workflows, narrowing the dispatch-only validation gap. The bumped dispatch-only callees (go-release inputs/secrets, deps-automerge behavior) still need the first-post-merge-dispatch watch and a one-line pin-revert recovery path.
