---
tag: dependabot
author: jay-flowers
category: gotcha
created_at: 2026-12-28T17:54:01Z
identity: dependabot-20261228T175401-jay-flowers
tier: draft
as_of: "replicator@881392b0fdb8a33abb1a402b62dbb15a6bfed342"
---

Dependabot group bumps of jflowers/ship workflows can leave a repository's signal-only Name guard check red while every changed file is clean: the generated PR body quotes upstream ship commit messages, and ship's repos.yaml registry commits can name a tool the org's repositories forbid naming. The guard's file-content and file-path checks still pass on the head commit, the CI OK aggregate stays green, and the Dependabot automerge job can proceed, because the guard is documented as a signal, not a required status check. Treat the red signal as PR-body maintenance — a maintainer edits or accepts the quoted body text — not as a defect in the pin bump, and expect the same red signal on every org repo receiving the same Dependabot wave (observed on the ship v0.14.1 wave).
