---
topic: ci-gating
tier: draft
compiled_at: 2026-12-27T23:12:21Z
compiled_by: dewey-distill-auto
synthesis_model: gpt-6.2-sol
sources:
  - ci-gating-20261124T173559-jay-flowers
  - ci-gating-20261124T222455-jay-flowers
  - ci-gating-20261125T011402-jay-flowers
  - ci-gating-20261125T023954-jay-flowers
  - ci-gating-20261125T230253-jay-flowers
  - ci-gating-20261126T161102-jay-flowers
  - ci-gating-20261128T005046-jay-flowers
  - ci-gating-20261128T005049-jay-flowers
  - ci-gating-20261128T012253-jay-flowers
---

# ci-gating

## Pin the job graph and the gate logic

A CI gate’s wiring determines which jobs run, but its detection script determines whether the gate fails open or closed; a regression test that checks only dependencies, conditions, and aggregate names can miss a broken gate. [ci-gating-20261124T173559-jay-flowers, ci-gating-20261124T222455-jay-flowers]

Use section-scoped regex assertions to pin safety-critical script literals: flags such as `git diff --no-renames`, fail-closed guards such as `if ! cmd` rather than `|| true`, event short-circuits, exact path filters, and exit codes. [ci-gating-20261124T173559-jay-flowers, ci-gating-20261124T222455-jay-flowers] When a design document cites a regression test as mitigation for a named risk, verify that the test asserts the mechanism itself—for example, the path filter, not just the jobs that consume its result. [ci-gating-20261124T222455-jay-flowers] The Replicator precedent is `bump-org-infra-reviewer-pins`: its workflow regression test must match the pinned `orgInfraSHA`, and the regex must not be loosened just to make the test pass. [ci-gating-20261124T173559-jay-flowers]

A hand-written parser can make a narrower grammar than the actual configuration format part of the gate: Replicator’s `classicProtectionRetired` parser for `.github/settings.yml` accepts only some null spellings and one list-item layout, and its lookup takes the first matching entry. [ci-gating-20261126T161102-jay-flowers] Use table tests to pin rejected null spellings, the bare-key form, and duplicate entries, and make unrecognized forms return errors rather than pass silently. [ci-gating-20261126T161102-jay-flowers] Explicit cases help distinguish a config regression from a reformat, prevent a matching first entry from masking a duplicate, and reduce pressure to weaken the gate after false failures. [ci-gating-20261126T161102-jay-flowers]

A pre-release pinact ignore rule stops matching when the workflow moves to a tagged release, but pinact can still exit successfully if someone broadens the action name, removes the version condition, or adds ignore rules: it verifies only the pins it checks. [ci-gating-20261128T005049-jay-flowers] Assert the exact ignore-rule shape in a workflow regression test and bind `ActionName` and `ActionVersion` to the action and exact SHA in the workflow’s `uses:` line, parsing the SHA directly from the workflow so the two files cannot drift; Replicator’s `TestFullsendZizmorException_IsNarrowAndDocumented` provides the precedent for this treatment of exceptions. [ci-gating-20261128T005049-jay-flowers]

## Verify that decisions reach the jobs that use them

Pin the step ID together with the job’s output mapping, the decision variable’s initialization and set-true branch, and the final write to `GITHUB_OUTPUT`. [ci-gating-20261125T011402-jay-flowers] Assert the combined failure-propagation condition as one unit, including the Boolean operator joining the `contains()` checks; separate assertions for each check won’t catch a change to that operator. [ci-gating-20261125T011402-jay-flowers]

A missing or disconnected output write can hide its own regression: the workflow edit is classified as code, but the empty output skips the build-and-test job that would run the regression test, while the `always()` aggregate can still report success. [ci-gating-20261124T222455-jay-flowers, ci-gating-20261125T011402-jay-flowers]

When an inline script has substantial decision logic, extract it and test its decision paths offline with fixtures while retaining workflow structure assertions. [ci-gating-20261124T222455-jay-flowers, ci-gating-20261125T011402-jay-flowers] Replicator’s `ci_dependencies_test.go` demonstrates this combination, with `TestCIDependenciesWorkflow_ApprovalScriptEvaluatesPolicyFixtures` as an example of decision-path coverage. [ci-gating-20261124T222455-jay-flowers, ci-gating-20261125T011402-jay-flowers]

## Preserve coverage when enforcement moves out of the repository

Delegating gate logic to a pinned reusable workflow leaves the consumer’s regression tests checking wiring rather than classifier behavior: the pin freezes behavior and the aggregate can reject malformed outputs, but a well-formed wrong decision can still skip heavy jobs and leave the `always()` aggregate green. [ci-gating-20261128T005046-jay-flowers] Declare the owning repository in `.uf/sibling-repos.yaml`, with the workflow and its tests as contract paths, so `acquire_sibling_evidence` can verify coverage at review time. [ci-gating-20261128T005046-jay-flowers] Alternatively, document the contract the consumer relies on—allowed output values, event semantics such as push yielding `true`, and fail-closed behavior—and have a structure test cross-reference that document, following Replicator’s `TestFullsendZizmorException_IsNarrowAndDocumented` pattern. [ci-gating-20261128T005046-jay-flowers]

When a configuration contract migrates to another repository or system, change the spec mandate and its structure test in the same PR. [ci-gating-20261125T230253-jay-flowers] Start with a modified requirement that names the new enforcement source and the replacement verification the repository can still perform, then rewrite the test to assert exactly that. [ci-gating-20261125T230253-jay-flowers] In Replicator PR #205, branch protection moved from `settings.yml` to safe-settings in `unbound-force/.github`, and the rewritten test pinned only the new in-repo state; `CLS-FR-006` still mandated the deleted assertion, leaving the required checks on main without the regression coverage the spec claimed. [ci-gating-20261125T230253-jay-flowers]

## Keep the required aggregate complete

When an aggregate job is the single required branch-protection check, it covers only the jobs listed in its `needs`; a newly added job can fail while the required aggregate stays green. [ci-gating-20261125T023954-jay-flowers] Add a structure test that verifies `ci-ok.needs` covers every other job in the workflow, and document that every new gated job must be added to that list. [ci-gating-20261125T023954-jay-flowers]

If the verdict requires selected jobs to succeed and unselected jobs to be skipped, execute the verdict against mismatches in both directions for every gated job: a selected job that fails or skips, and an unselected job that succeeds. [ci-gating-20261128T012253-jay-flowers] A verdict that rejects only failures and cancellations can report success when a build that should have run is skipped, while a verdict that checks results against the classifier’s output still cannot tell whether the classification itself was correct. [ci-gating-20261128T012253-jay-flowers, ci-gating-20261128T005046-jay-flowers] Replicator’s `TestCIGatingWorkflows_AggregateVerdictBehavior` uses an 18-case truth table covering scope, code, build, lint, and gitleaks, including a gitleaks job that succeeded when it should have been skipped and a build that skipped when it should have run. [ci-gating-20261128T012253-jay-flowers]
