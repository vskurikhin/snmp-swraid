# snmp-swraid

This C module exposes Linux software RAID data from `/proc/mdstat` through a read-only Net-SNMP agent module.

- `swRaidMIB.c` and `swRaidMIB.h` register the table, scalars, and cache. Keep `init_swRaidMIB` compatible with the `dlmod swRaidMIB` entry in `README`.
- `swRaidMIB_access.c` and `swRaidMIB_access.h` parse input, manage cached rows, and expose iterator callbacks and accessors. Check buffer bounds, ownership, and pointer lifetimes on success, failure, and reload.
- Treat `SWRAID-MIB.txt` as the public contract. Preserve OIDs, indexes, ASN.1 types, string lengths, and the status values inactive(1), active(2), and faulty(3). Keep the table and both error scalars consistent.

## Build and verification

- For C changes, run `make` in a fresh Linux build directory containing the Makefile and C sources and headers. Use GNU make, GCC, Net-SNMP development headers, and `net-snmp-config`. Check diagnostics and verify that `swRaidPlugin.so` loads in an isolated `snmpd`.
- Reproduce parser changes with a test build that defines `PATH_MDSTAT` as a quoted fixture path. Keep the production default. Use synthetic data for faults and recovery. Never change a live RAID array for a test.
- Check the first GETNEXT before a warm-up walk, table traversal, and GET of `.100.0` and `.101.0` under `.1.3.6.1.4.1.2021.13.18`. Compare values before and after cache expiry (60 seconds by default). Check agent logs and shutdown.
- This repository has no built-in test target. If the sibling checkout is available, run `SNMP_SWRAID_DIR="$PWD" sh ../check-swraid/t/integration/run.sh` from this repository root in the Linux environment described in the sibling README. Compare failures with the baseline and report skipped checks.

## Owner-controlled workflow

Only the Owner selects the task and starts each stage, including retries. Run one stage per invocation. Never delegate, switch roles, launch another agent (including via shell or API), or advance automatically. Report the artifact paths, blockers, and status to the Owner, then stop. Only the Owner closes a task.

| Stage | Role | What `OK` means |
| --- | --- | --- |
| Planning | TeamLead | The brief, ADR rationale, verification plan, and both assignments are ready. A brief-only request ends with the brief and planning report. |
| Implementation | Developer | The implementation meets each Owner criterion and required checks passed on the reported revision. |
| Independent Review | Reviewer | The current revision and evidence were independently checked against all criteria. |
| Final Acceptance | TeamLead | Both reports are `OK` for the current revision, all criteria are supported, and the Owner can close the task. |

A planning `OK` never approves implementation. Run Final Acceptance only when the Owner explicitly requests it. Record the stage in the TeamLead report. The Owner decides whether to close the task after Final Acceptance.

### Evidence and rework

- Use the Owner's original criterion numbers and meaning throughout. For each criterion, record expected and observed behavior, evidence location, and any gaps. Keep build and symbol checks separate from functional results.
- Identify the tested revision with a commit ID for a clean tree or a saved patch or file hashes covering all relevant local changes, including untracked files. Compare it with the actual code during review and acceptance. A branch name or commit ID alone cannot identify uncommitted changes.
- For cache changes, require synthetic mdstat inputs, cold GETNEXT for populated and empty tables, and a first GET of each error scalar after separate restarts. Change the fixture while the agent runs. Capture the table and both scalars before expiry and the first response after expiry, the effective timeout, elapsed time, load logs, and shutdown result. Verify that one reload serves all three objects. Startup success alone cannot establish refresh behavior.
- Return `REWORK` for missing required inputs, failed or skipped required checks, contradictory evidence, an unverified revision, or unresolved blockers. Code inspection cannot replace a required runtime test. Report the affected criteria, evidence, and corrective action. Keep findings even when an earlier stage already blocks approval.
- The Owner may restart TeamLead for a planning correction or Developer for implementation fixes. After a relevant change, repeat affected checks, Independent Review, and Final Acceptance in separate Owner-started runs. Prior approvals do not carry over to changed code or criteria.
- Verify written artifacts by reading them back. Never claim a file was created or a command succeeded without confirmation. End each response with the current stage's status alone on the last line. If writing fails, report the failure and return `REWORK`.

Workflow verdicts are independent of RAID status values.

## Task files and reports

Use repository-relative paths. Owner requests in `.ai/Owner/task-<NUMBER>.md` are read-only Russian source documents. For a numbered request, TeamLead reads the matching file first and links it from the English brief. Preserve its task and ADR numbers, scope, priorities, and numbered acceptance criteria. Process only the requested tasks.

TeamLead, developer, and reviewer write all artifacts under `.ai/` in English, including titles, assignments, and reports. Keep literal test inputs, identifiers, and diagnostics intact. TeamLead prepares assignments for the Owner to use in separate runs. Each role writes its own report.

| Role | Assignment | Report |
| --- | --- | --- |
| TeamLead | `.ai/TeamLead/task-<NUMBER>.md` | `.ai/TeamLead/report-<NUMBER>.md` |
| Developer | `.ai/developer/task-<NUMBER>.md` | `.ai/developer/report-<NUMBER>.md` |
| Reviewer | `.ai/reviewer/task-<NUMBER>.md` | `.ai/reviewer/report-<NUMBER>.md` |

- Use one four-digit number throughout the workflow, starting at `0001`. Reuse the assigned number. For a new unnumbered task, TeamLead chooses the next number after the highest existing task or report across all four directories, including `.ai/Owner/`. Never overwrite an unrelated task.
- Read existing assignments by exact path. The local `.ai` directories are ignored by Git. Return the paths explicitly to the Owner and keep them out of commits.
- Each assignment states the task ID, title, matching ADR ID, goal, role-specific work, constraints, numbered acceptance criteria, and required evidence. Preserve the same criteria across roles.
- On rework, update the same files. Keep prior findings and their resolution in the report body. Refresh the date and status for the latest attempt.

### Final Acceptance

Update only `.ai/TeamLead/report-<NUMBER>.md`. Preserve the planning result and earlier attempts in the body. Refresh the single header with the current date and verdict. Read the Owner request, all three assignments, both downstream reports, earlier TeamLead findings, actual changes, and test evidence. Check for missing files and contradictory results even when both reports say `OK`.

Under `# Final Acceptance`, include `## Acceptance Criteria Verification` (one entry per Owner criterion), `## Implementation Summary`, `## Review Summary`, `## Remaining Risks`, and `## Closure Recommendation`. Cite the reviewed revision. Recommend closure only when every condition passes. Otherwise specify what the Owner should have rechecked and by which role.

### Report template

Write Markdown directly, without the surrounding code fence. Replace `<NUMBER>` in both IDs with the same four digits, `<title>` with the task title, and `<DATE>` with the report date in `YYYY-MM-DD` format. Replace `[OK|REWORK]` with exactly one value, `OK` or `REWORK`.

```markdown
- **TASK**: task-<NUMBER> — <title>
- **DECISION**: ADR-<NUMBER>
- **DATE**: <DATE>
- **STATUS**: [OK|REWORK]

# Checking Preconditions

State what was verified, what evidence was available, and what was missing.

# General

Summarize the request, work completed, decisions, and remaining blockers.

# Change area

List the files or components changed or inspected and the affected behavior.

# Acceptance criteria

For each numbered criterion, give the result and supporting evidence. Identify
checks that were not run and explain any required follow-up.
```
