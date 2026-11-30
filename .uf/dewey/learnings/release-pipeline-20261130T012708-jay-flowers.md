---
tag: release-pipeline
author: jay-flowers
category: gotcha
created_at: 2026-11-30T01:27:08Z
identity: release-pipeline-20261130T012708-jay-flowers
tier: draft
as_of: "replicator@922ebb38bc5a5d37c6b76caf001fb893907f80ce"
---

Dropping an optional override secret from a release caller (here MACOS_SIGN_IDENTITY) makes the derived value authoritative: the developer identity now comes solely from the .p12 contents via security find-identity. That is safe only while the .p12 holds exactly one Developer ID Application identity; if it ever holds several, the callee may sign with the wrong one and there is no caller-side override left. When a recovery escape hatch like this is removed, record in the release runbook that recovery means regenerating a single-identity .p12 or temporarily re-adding the secret, so an operator debugging a signing failure is not left without a documented path.
