---
topic: ci-pinning
tier: draft
compiled_at: 2026-12-27T23:12:47Z
compiled_by: dewey-distill-auto
synthesis_model: gpt-6.2-sol
sources:
  - ci-pinning-20261123T233039-jay-flowers
  - ci-pinning-20261128T184221-jay-flowers
  - ci-pinning-20261130T175329-jay-flowers
---

# ci-pinning

## Reviewing Dependabot workflow pins

SRE review of Dependabot PRs that bump pinned third-party GitHub reusable workflows is verification-only. [ci-pinning-20261123T233039-jay-flowers, ci-pinning-20261130T175329-jay-flowers]

- Confirm that the new 40-character SHA matches the commit the annotated release tag dereferences to, not the SHA of the tag object itself. [ci-pinning-20261123T233039-jay-flowers]
- Confirm that the version comment names that release tag. [ci-pinning-20261123T233039-jay-flowers]
- Confirm that the pinned workflow path exists at that commit. [ci-pinning-20261123T233039-jay-flowers]
- Compare the caller’s `with:` inputs with the upstream input contract. [ci-pinning-20261123T233039-jay-flowers]

The SHA, version comment, and path are checkable at review time, but GitHub validates reusable-workflow inputs only when the workflow executes, not when PR CI parses the changed file. [ci-pinning-20261123T233039-jay-flowers] A green PR suite therefore does not establish input compatibility. [ci-pinning-20261123T233039-jay-flowers, ci-pinning-20261130T175329-jay-flowers] Use the dependency-review release-age gate and observe the first post-merge dispatch rather than adding PR-time checks to cover this runtime gap. [ci-pinning-20261123T233039-jay-flowers] Keep a path to revert the pin if the dispatch fails. [ci-pinning-20261130T175329-jay-flowers]

## Grouped `jflowers/ship` updates

A grouped Dependabot bump moves `go-release.yml` and `deps-automerge.yml` to the same SHA in one PR. [ci-pinning-20261130T175329-jay-flowers] PR CI validates neither updated pin: the release consumer runs only on `workflow_dispatch`, and the PR-event automerge consumer runs the base-branch copy. [ci-pinning-20261130T175329-jay-flowers]

For the `v0.12.0` bump, verify that `3b0ce8bf...` is the commit the annotated tag dereferences to. [ci-pinning-20261130T175329-jay-flowers] Use `gh api repos/jflowers/ship/contents/...?ref=<sha>` to confirm that `.github/workflows/{go-release,deps-automerge}.yml` exist at the pinned commit and that the upstream workflows still accept the caller’s `tag` and `ci_checks` inputs and all five `MACOS_*` secrets. [ci-pinning-20261130T175329-jay-flowers]

## Retiring pinact exemptions

In `.pinact.yaml`, ignore rules keyed on `ActionName` and `ActionVersion` match the action and commit SHA, not the adjacent version comment. [ci-pinning-20261128T184221-jay-flowers] Changing only the comment to `# vX.Y.Z` leaves the exemption active and verification by `pinact --verify` suppressed. [ci-pinning-20261128T184221-jay-flowers] When a previously untagged pinned commit receives a release tag, explicitly remove or re-key the ignore rule and correct its justification in the same change. [ci-pinning-20261128T184221-jay-flowers]
