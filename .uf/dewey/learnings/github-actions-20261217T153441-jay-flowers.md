---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-17T15:34:41Z
identity: github-actions-20261217T153441-jay-flowers
tier: draft
as_of: "replicator@165d15a91658f28c5486b072c447468b9ded8812"
---

In GitHub Actions, a run step with no `shell:` key executes on Linux as `bash -e {0}`; an in-script `set -uo pipefail` composes with that implicit -e rather than replacing it (explicit `shell: bash` is even stricter: `-eo pipefail`). Aggregation patterns that collect a status variable inside `if` conditions are -e-safe, but a script whose author believes "-e is off" is already running with it — opting out requires `set +e` as the first line of the run block.
