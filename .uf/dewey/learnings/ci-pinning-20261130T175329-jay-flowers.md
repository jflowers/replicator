---
tag: ci-pinning
author: jay-flowers
category: gotcha
created_at: 2026-11-30T17:53:29Z
identity: ci-pinning-20261130T175329-jay-flowers
tier: draft
as_of: "replicator@ba4827c55e95b5ba0e05d881038cbe42593791f3"
---

A Dependabot grouped bump of jflowers/ship reusable workflows moves both go-release.yml (workflow_dispatch-only consumer) and deps-automerge.yml to the same new SHA in one PR. Neither bump is validated by PR CI: the release consumer only validates the callee contract at dispatch, and the PR-event automerge consumer runs the base-branch copy. SRE review is verification-only — confirm 3b0ce8bf... equals the commit the v0.12.0 annotated tag dereferences to (tag object target, not the tag SHA), that .github/workflows/{go-release,deps-automerge}.yml exist at that commit, and that v0.12.0 still accepts the caller's `tag`/`ci_checks` inputs and the five MACOS_* secrets (gh api repos/jflowers/ship/contents/...?ref=<sha>). Compensate the residual runtime-only gap by watching the first post-merge dispatch and keeping a revert-the-pin path — a green PR suite is not proof.
