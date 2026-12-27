---
topic: ci-cd
tier: draft
compiled_at: 2026-12-27T23:12:06Z
compiled_by: dewey-distill-auto
synthesis_model: gpt-6.2-sol
sources:
  - ci-cd-20261124T225430-jay-flowers
  - ci-cd-20261124T230137-jay-flowers
  - ci-cd-20261125T205649-jay-flowers
  - ci-cd-20261125T212559-jay-flowers
  - ci-cd-20261128T005043-jay-flowers
---

# ci-cd

## Path-Based CI Gating

A job-level `if:` on a GitHub Actions reusable workflow call (`uses:`) gates the entire call: skipping the calling job skips every check bundled in the called workflow [ci-cd-20261124T225430-jay-flowers]. Before adding a path-based gate, inventory the bundled checks—including linters, secret scanners, and PR-title or commitlint validation—and move any check that must still run to an ungated job [ci-cd-20261124T225430-jay-flowers]. Otherwise, the required aggregate check can report green even though a validation never ran [ci-cd-20261124T225430-jay-flowers].

In `pull_request` workflows, a three-dot diff (`git diff BASE...HEAD`) based on `github.event.pull_request.base.sha` can count changes from main as PR changes after an “Update branch” event: if the base SHA is stale, the merge base can be that stale SHA, causing the path gate to run everything [ci-cd-20261124T230137-jay-flowers]. With the default `pull_request` checkout of `refs/pull/N/merge`, use `git diff --name-only --no-renames HEAD^1 HEAD` to compare the merge commit with its first parent, the current base tip, without relying on the event’s base SHA [ci-cd-20261124T230137-jay-flowers]. Guard for merge conflicts, when the merge ref is absent [ci-cd-20261124T230137-jay-flowers].

Moving the CI classifier to an external reusable workflow removes the in-repo push short-circuit and its behavioral test, so verify that the external classifier returns `true` to run everything on pushes to main [ci-cd-20261128T005043-jay-flowers]. A result other than `true` can skip checks required by release preflight, such as `Build and Test` and `Standardized CI / Run linters`, causing the aggregate check to fail and blocking releases [ci-cd-20261128T005043-jay-flowers].

## Updating Reusable Workflow Pins

A Dependabot PR that changes a reusable workflow SHA used by `pull_request_target` does not test the new pin: the event runs the base-branch copy of the workflow, which still uses the old SHA [ci-cd-20261125T205649-jay-flowers]. Treat the bump as post-merge validated: watch the first real dispatch as a smoke check and be ready to revert the pin if it fails [ci-cd-20261125T205649-jay-flowers].

Update paired reusable workflow pins atomically in one PR—for example, fullsend’s `reusable-dispatch.yml` caller and `reusable-prioritize.yml` callee—rather than bumping either one first [ci-cd-20261125T212559-jay-flowers]. GitHub validates the caller’s `with:` block against the callee’s declared inputs, so a required or changed input can break dispatch when the pins are out of sync, regardless of which pin moves first [ci-cd-20261125T212559-jay-flowers]. For a `workflow_dispatch`-only callee, PR checks do not exercise the dispatch, and per-file SHA or tag verification does not establish that the two versions are compatible [ci-cd-20261125T212559-jay-flowers].
