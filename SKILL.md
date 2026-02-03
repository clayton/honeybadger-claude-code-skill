---
name: honeybadger
description: Query and investigate Honeybadger error data across all projects. View faults, notices, deploys, trends, and manage fault status.
---

<objective>
Query the Honeybadger API to investigate errors, view backtraces and request context, analyze trends, correlate with deploys, and manage fault status. Use the shell scripts in this skill's `scripts/` directory for all API interaction.
</objective>

<env>
Required: `HONEYBADGER_AUTH_TOKEN` in `~/.claude/.env`
Rate limit: 360 requests/hour. Scripts use conservative defaults.
</env>

<terminology>
- **Fault** = Error (grouped error type, shown as "Error" in Honeybadger UI)
- **Notice** = Occurrence (individual instance of a fault)
</terminology>

<operations>
All scripts are in `~/.claude/skills/honeybadger/scripts/`.

**1. List projects**
```bash
bash ~/.claude/skills/honeybadger/scripts/list-projects.sh
```

**2. List faults (search/filter)**
```bash
bash ~/.claude/skills/honeybadger/scripts/list-faults.sh \
  --project-id ID [--query Q] [--order recent|frequent] [--limit N] \
  [--occurred-after DATE] [--occurred-before DATE]
```

**3. Get fault details**
```bash
bash ~/.claude/skills/honeybadger/scripts/get-fault.sh \
  --project-id ID --fault-id ID
```

**4. List notices (occurrences with backtrace, context)**
```bash
bash ~/.claude/skills/honeybadger/scripts/list-notices.sh \
  --project-id ID --fault-id ID [--limit N] \
  [--created-after DATE] [--created-before DATE]
```

**5. Fault summary (counts by status/environment)**
```bash
bash ~/.claude/skills/honeybadger/scripts/fault-summary.sh --project-id ID
```

**6. Fault trend (occurrence chart over time)**
```bash
bash ~/.claude/skills/honeybadger/scripts/fault-trend.sh \
  --project-id ID --fault-id ID [--period hour|day|week|month]
```

**7. List deploys**
```bash
bash ~/.claude/skills/honeybadger/scripts/list-deploys.sh \
  --project-id ID [--environment ENV] [--limit N] \
  [--created-after DATE] [--created-before DATE]
```

**8. Update fault (resolve, ignore, assign)**
```bash
bash ~/.claude/skills/honeybadger/scripts/update-fault.sh \
  --project-id ID --fault-id ID [--resolve] [--ignore] [--unignore] [--assignee-id ID]
```
</operations>

<investigation_workflow>
Standard investigation flow:

1. `list-projects.sh` -- find the project ID
2. `fault-summary.sh` -- get an overview of error counts
3. `list-faults.sh` -- search for specific faults (use --query for filtering)
4. `get-fault.sh` -- get full details on a specific fault
5. `list-notices.sh` -- examine individual occurrences (backtraces, request data)
6. `list-deploys.sh` -- correlate errors with deployments
7. `fault-trend.sh` -- check if errors are increasing or decreasing

For detailed workflows, see `references/INVESTIGATION_PLAYBOOK.md`.
</investigation_workflow>

<search_syntax>
The `--query` flag on `list-faults.sh` supports Honeybadger search syntax:

| Filter | Example |
|--------|---------|
| Environment | `environment:production` |
| Error class | `class:NoMethodError` |
| Component | `component:UsersController` |
| Action | `action:show` |
| Tag | `tag:critical` |
| Resolved | `is:resolved` / `-is:resolved` |
| Ignored | `is:ignored` / `-is:ignored` |
| Assigned | `is:assigned` / `-is:assigned` |
| Free text | `connection refused` |

Combine: `--query "environment:production -is:resolved class:ActiveRecord::ConnectionNotEstablished"`
</search_syntax>

<references>
- `references/API_REFERENCE.md` -- Complete Honeybadger API endpoint docs
- `references/INVESTIGATION_PLAYBOOK.md` -- Structured investigation workflows and triage patterns
</references>
