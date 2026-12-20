---
name: fleet
description: Inventories Mike's headless T3 hosts or performs a requested fleet rollout with per-host checks. Use for fleet status, doctor and deployment requests.
---
# Fleet

Example invocations include `$fleet doctor` and `$fleet install skill council`.

1. Default to inventory only. Use t3_environment_links and match exact labels omarchy, pi and x230-builder. Show missing, unreachable, unexpected and read-only machines separately. Never substitute hosts or include GUI/yadm unless requested. Respect narrower explicit targets.
2. For doctor, check available providers and models per host. When remote checks are authorized and supported, use a single read-only job per host to check CPU count, load, available memory, disk, requested project and tool prerequisites and skill visibility. Distinguish advertised models from successful probes. Report unknowns without guessing. Don't change configuration during doctor.
3. For requested changes, identify the source, desired state, functional check and rollback. Reconcile target mismatches before bulk changes. Read the destination first. Preserve unrelated edits and refuse to clobber conflicts. Adapt once before distribution. Headless machines need direct files, independent of yadm.
4. Pilot one eligible machine. For skills, copy the complete skill directory, compare relative file checksums, verify SKILL.md metadata and ensure ~/.claude/skills/<name> resolves to ~/.agents/skills/<name> unless already discovered elsewhere. Never replace a conflicting link. Check discovery from the consumer if available. Label filesystem-only checks as such.
5. Stop on pilot failure. After success use the dispatch workflow for remaining hosts, one job per host covering installation and verification. Use T3 environment IDs and host-local projects. Never include credentials in prompts. Finish with one row per host showing result, proof, remaining blockers and rollback if changed.
