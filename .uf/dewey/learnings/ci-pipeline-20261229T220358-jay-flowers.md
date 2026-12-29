---
tag: ci-pipeline
author: jay-flowers
category: gotcha
created_at: 2026-12-29T22:03:58Z
identity: ci-pipeline-20261229T220358-jay-flowers
tier: draft
as_of: "replicator@1412d7738f53f43cc11720107c60505f195dfb89"
---

A SHA pin bump is not behavior-neutral when the pinned reusable workflow carries repo-facing defaults: jflowers/ship's pr-scope.yml v0.14.2 adds `.uf/schemas/` to its toolkit_paths default, widening which pull requests the scope job classifies as chore and skips Build and Test / Standardized CI for. When bumping such a pin, update every in-repo document that enumerates the workflow's defaults in the same PR — replicator's AGENTS.md CI Parity Gate scope description is the canonical example, and the pr-scope adoption (PR #217) updated that section alongside the classifier change.
