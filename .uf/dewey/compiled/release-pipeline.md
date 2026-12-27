---
topic: release-pipeline
tier: draft
compiled_at: 2026-12-27T23:13:02Z
compiled_by: dewey-distill-auto
synthesis_model: gpt-6.2-sol
sources:
  - release-pipeline-20261123T192645-jay-flowers
  - release-pipeline-20261126T163108-jay-flowers
  - release-pipeline-20261126T175538-jay-flowers
  - release-pipeline-20261130T005153-jay-flowers
  - release-pipeline-20261130T005154-jay-flowers
  - release-pipeline-20261130T010657-jay-flowers
  - release-pipeline-20261130T010658-jay-flowers
  - release-pipeline-20261130T012708-jay-flowers
---

# release-pipeline

## Pinning external reusable workflows

Pin external reusable workflows to a full 40-character commit SHA (CI-001/CI-002) to protect integrity: force-pushing the external repository cannot substitute different workflow content behind the pin. [release-pipeline-20261123T192645-jay-flowers]
Assess availability and governance separately: deleting or transferring the external repository can break the pipeline, and your organization’s review and branch-protection rules do not apply to code outside the organization. [release-pipeline-20261123T192645-jay-flowers]

## Changing the release secret contract

For a `workflow_dispatch`-only release workflow, PR CI does not validate changes to the caller’s secret mappings; an incompatible change can first fail at dispatch, before tagging. [release-pipeline-20261130T005153-jay-flowers, release-pipeline-20261130T010658-jay-flowers]
Before removing a mapping, inspect the callee at the exact pinned SHA, not at the tag or `main`, for example with `gh api "repos/<owner>/<repo>/contents/.github/workflows/<file>?ref=<sha>"`. [release-pipeline-20261130T010657-jay-flowers]

- **Workflow declaration:** Confirm that `on.workflow_call.secrets.<NAME>.required` is `false`; a required secret cannot be omitted. [release-pipeline-20261130T005153-jay-flowers, release-pipeline-20261130T010657-jay-flowers]
- **Settings gate:** Confirm that the omitted secret is outside the callee’s all-or-none set and that the caller still supplies the complete set when signing is enabled; an optional secret in the declaration can still be required by this gate. [release-pipeline-20261130T005153-jay-flowers, release-pipeline-20261130T010657-jay-flowers]
- **Runtime fallback:** Confirm that the callee derives the omitted value from another input so the release step does not silently degrade, and update the pin if the needed fallback landed after the pinned commit. [release-pipeline-20261130T005153-jay-flowers, release-pipeline-20261130T010657-jay-flowers]

For example, `jflowers/ship` v0.10.0 declares `MACOS_SIGN_IDENTITY` optional and checks only the other five secrets, so a caller that passes those five can still produce signed artifacts using the identity derived from the `.p12`. [release-pipeline-20261130T010657-jay-flowers]
Without the override, the identity returned by `security find-identity` from the `.p12` is authoritative: keep exactly one Developer ID Application identity in the file, since multiple identities can cause the callee to sign with the wrong one. [release-pipeline-20261130T012708-jay-flowers]
Document both recovery options in the runbook: regenerate a single-identity `.p12` or temporarily re-add `MACOS_SIGN_IDENTITY`. [release-pipeline-20261130T012708-jay-flowers]

Update `AGENTS.md` and the workflow header in the same PR as any caller-side secret change, because this dispatch-only path relies on human review through the Documentation Gate rather than PR CI. [release-pipeline-20261130T005153-jay-flowers, release-pipeline-20261130T010658-jay-flowers]
Search the repository for both the old count (for example, `all six MACOS`) and the removed secret name, since the runbook and workflow header can go stale independently. [release-pipeline-20261130T010658-jay-flowers]

## Moving secrets to organization scope

When sharing organization secrets across dewey, gaze, and replicator, map them by name in the reusable-workflow call because `secrets: inherit` does not cross owners. [release-pipeline-20261130T005154-jay-flowers]
Confirm each secret’s repository grant before merging: a missing grant resolves to an empty string, and the fail-closed settings gate aborts at dispatch. [release-pipeline-20261130T005154-jay-flowers]
Run the first release promptly after the migration and document the organization-secret dependency and how to re-create the secret from the `.p12`; reverting the PR cannot restore a deleted repository secret. [release-pipeline-20261130T005154-jay-flowers]

## Post-release Homebrew verification

For replicator, set ship’s `tap_install_check` to `"$HOMEBREW_PREFIX/bin/replicator" --version`; the Cobra root command sets `Version: Version` in `cmd/replicator/main.go`, so `--version` prints the version and exits successfully, independently of the explicit `version` subcommand. [release-pipeline-20261126T163108-jay-flowers]
Ship runs the check as `HOMEBREW_PREFIX=$(brew --prefix) bash -euo pipefail -c "$CHECK"`, so the prefix is available and a nonzero exit fails the check. [release-pipeline-20261126T163108-jay-flowers]
The check runs after `publish-cask`: failure marks the release run red but does not roll back the already-published release. [release-pipeline-20261126T163108-jay-flowers]

Treat the `tap_install_check` string input in `jflowers/ship` v0.10.0 as a liveness smoke test: it can show that the installed binary runs, but only `HOMEBREW_PREFIX` is guaranteed in the check’s environment, so printing a version does not establish that it matches the release tag. [release-pipeline-20261126T175538-jay-flowers]
To assert version identity, read the expected cask version from `brew info --cask <name>`, or change the reusable workflow to pass the release tag into the check’s environment; the consumer alone cannot add that environment variable. [release-pipeline-20261126T175538-jay-flowers]
