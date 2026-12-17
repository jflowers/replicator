---
tag: ci-gating
author: jay-flowers
category: gotcha
created_at: 2026-12-17T15:34:42Z
identity: ci-gating-20261217T153442-jay-flowers
tier: draft
as_of: "replicator@165d15a91658f28c5486b072c447468b9ded8812"
---

In repositories whose branch protection requires only an aggregate check (replicator: `CI OK`, per ci.yml's header 'The CI OK aggregate is the only required check'), a newly added standalone guard workflow reports failures but cannot block merges until the org-level required-checks ruleset includes it — the workflow file alone carries no enforcement. A PR that adds a guard workflow must pair with a ruleset update in the org's safe-settings (outside the repo), or fold the guard into the required aggregate's job set; otherwise the guard is advisory-only from the moment it merges.
