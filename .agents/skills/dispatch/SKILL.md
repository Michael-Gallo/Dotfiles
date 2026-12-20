---
name: dispatch
description: Coordinates an explicitly requested batch of independent T3 jobs with per-host limits and completion-driven scheduling. Use for dispatch or queue requests.
---
# Dispatch

Run only when explicitly requested.

Example — `$dispatch --per-host 2 validate issues 12, 18 and 24 and open PRs for valid fixes`.

1. Parse jobs, dependencies, allowed hosts, positive integer capacity, outputs and stopping point. Default to local execution. Use the fleet inventory for explicitly requested remote work. Keep private inputs on their authorized hosts. For a dry run show the assignment and stop before launching.
2. Use T3 capabilities and project listings to verify host, provider, model and checkout. Honor explicit model choices. Otherwise prefer Codex gpt-6.3-astra with reasoningEffort low for mechanical work, medium for normal implementation and high for risky reasoning. Report unavailable requirements without silently switching providers.
3. Maintain a ledger in the coordinator context with job, host, dependencies, owner, output path, task ID, status and proof. Reconcile existing jobs before resuming. Count distinct active or starting workers on each host including other visible work, excluding this coordinator. Default to two concurrent workers per host. Subtract existing workers from capacity, never double-count a local launch. Reduce for known resource pressure. If capacity is unknown or full, leave jobs pending. This is a cooperative limit within the batch, not a system-wide lock.
4. Start only ready jobs with free slots. Use T3 delegate_task for requested background work. Give each child the complete brief, acceptance checks and explicit boundaries. Use worktree isolation for independent code changes. Serialize overlapping writes. Do not nest dispatchers or create top-level threads without explicit direction.
5. On completion notification read the result, verify evidence, release the slot and launch the next ready job. Follow each task's returned next instructions. Never poll. Retry a transient failure once only after confirming no partial side effects. Block dependent jobs on failure. If no wake source remains, return the pending ledger and blockers without claiming background scheduling.
6. Report only actionable blockers or the consolidated outcome with artifact links, checks and pending jobs. Never infer permission to merge, submit or publish.
