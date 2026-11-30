---
tag: address-feedback
author: jay-flowers
category: gotcha
created_at: 2026-11-30T01:14:50Z
identity: address-feedback-20261130T011450-jay-flowers
tier: draft
as_of: "replicator@2fc2d7cfb4922d24371accd75bb315626a6e525e"
---

`.opencode/commands/uf.address-feedback.md` Section 4.7 mandates calling the `write_feedback_triage_artifact` plugin tool, but no plugin in the replicator repo registers it: `.opencode/plugins/uf-workflow/index.ts` registers `post_feedback_replies` and `file_feedback_issue` only, the input/output Zod schemas live un-wired in `.opencode/lib/feedback-replies.ts` (WriteFeedbackTriageArtifactInputSchema, design D2), and `schemas/feedback-triage/v1.1.0.schema.json` does not exist in the repo. A `/uf.address-feedback` run therefore completes phases 1 through 4.6 (code, push, replies, thread resolution, issue filing) and then must stop at 4.7 with the artifact unwritten and the `uf.address-feedback` progress state uncleared (the tool owns the clear). Do not hand-assemble the 1.1.0 envelope — the tool owns rendering, validation, round scanning, atomic write, and progress clearing, and the envelope schema is absent. Observed on PR unbound-force/replicator#224 (2026-11-30); re-check whether a later uf plugin scaffold wires the factory before assuming the gap persists.
