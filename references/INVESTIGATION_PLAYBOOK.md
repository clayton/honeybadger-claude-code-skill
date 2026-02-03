# Honeybadger Investigation Playbook

Structured workflows for common error investigation scenarios.

## 1. Triage -- "What's breaking right now?"

**Goal:** Quickly identify the most impactful current errors.

```bash
SCRIPTS=~/.claude/skills/honeybadger/scripts

# Step 1: Find the project
bash $SCRIPTS/list-projects.sh

# Step 2: Get fault counts overview
bash $SCRIPTS/fault-summary.sh --project-id PROJECT_ID

# Step 3: List recent unresolved faults in production
bash $SCRIPTS/list-faults.sh --project-id PROJECT_ID \
  --query "environment:production -is:resolved" \
  --order frequent --limit 10

# Step 4: Deep dive into the top fault
bash $SCRIPTS/get-fault.sh --project-id PROJECT_ID --fault-id FAULT_ID
bash $SCRIPTS/list-notices.sh --project-id PROJECT_ID --fault-id FAULT_ID --limit 3
```

**What to look for:**
- Faults with high occurrence counts (frequent order surfaces these)
- Errors that started recently (`created_at` near now)
- Errors with user context (real users affected vs background jobs)

## 2. Post-Deploy Check -- "Did this deploy break anything?"

**Goal:** Determine if a recent deployment introduced new errors.

```bash
SCRIPTS=~/.claude/skills/honeybadger/scripts

# Step 1: Find the recent deploy
bash $SCRIPTS/list-deploys.sh --project-id PROJECT_ID \
  --environment production --limit 5

# Step 2: List faults that occurred after the deploy
bash $SCRIPTS/list-faults.sh --project-id PROJECT_ID \
  --query "environment:production -is:resolved" \
  --occurred-after "DEPLOY_TIMESTAMP" --order recent

# Step 3: Check if any existing faults spiked
bash $SCRIPTS/fault-trend.sh --project-id PROJECT_ID \
  --fault-id FAULT_ID --period hour
```

**What to look for:**
- New fault IDs (created_at after deploy time)
- Existing faults with sudden count increases
- Errors in components touched by the deploy

## 3. Root Cause Analysis -- Deep Dive

**Goal:** Understand exactly why an error is happening.

```bash
SCRIPTS=~/.claude/skills/honeybadger/scripts

# Step 1: Get full fault details
bash $SCRIPTS/get-fault.sh --project-id PROJECT_ID --fault-id FAULT_ID

# Step 2: Examine multiple recent notices
bash $SCRIPTS/list-notices.sh --project-id PROJECT_ID \
  --fault-id FAULT_ID --limit 5

# Step 3: Read the source code at backtrace locations
# Use the backtrace file:line info from notices to read relevant source files
```

**Checklist:**
- [ ] Read the backtrace -- what file/line/method?
- [ ] Compare multiple notices -- same backtrace or varying?
- [ ] Check request params -- is specific input triggering it?
- [ ] Check user context -- one user or many?
- [ ] Check environment vars -- config issue?
- [ ] Read the source code at the failing line
- [ ] Check git blame for recent changes to that code

## 4. Trend Analysis -- "Is this getting worse?"

**Goal:** Understand error trends over time and correlate with deploys.

```bash
SCRIPTS=~/.claude/skills/honeybadger/scripts

# Step 1: View occurrence trend
bash $SCRIPTS/fault-trend.sh --project-id PROJECT_ID \
  --fault-id FAULT_ID --period day

# Step 2: Overlay with deploy history
bash $SCRIPTS/list-deploys.sh --project-id PROJECT_ID \
  --environment production --limit 20

# Step 3: Narrow to specific time window
bash $SCRIPTS/list-notices.sh --project-id PROJECT_ID \
  --fault-id FAULT_ID \
  --created-after "2024-01-15T00:00:00Z" \
  --created-before "2024-01-16T00:00:00Z"
```

**What to look for:**
- Correlation between deploy timestamps and occurrence spikes
- Gradual increase (growing data issue) vs sudden spike (code change)
- Day-of-week or time-of-day patterns (traffic-related)

## 5. Bulk Triage -- Clean Up Unresolved Errors

**Goal:** Reduce noise by resolving or ignoring old/irrelevant errors.

```bash
SCRIPTS=~/.claude/skills/honeybadger/scripts

# Step 1: Find old unresolved faults with few occurrences
bash $SCRIPTS/list-faults.sh --project-id PROJECT_ID \
  --query "-is:resolved -is:ignored" --order recent --limit 50

# Step 2: For each candidate, check last occurrence
bash $SCRIPTS/get-fault.sh --project-id PROJECT_ID --fault-id FAULT_ID

# Step 3: Resolve or ignore stale faults
bash $SCRIPTS/update-fault.sh --project-id PROJECT_ID \
  --fault-id FAULT_ID --resolve
```

**Triage rules of thumb:**
- No occurrences in 30+ days, low count -> resolve
- Known third-party issue, no fix available -> ignore
- Duplicate of another fault -> resolve
- Active, affects users -> keep open, investigate

## Error Classification Patterns

| Pattern | Likely Cause | Action |
|---------|-------------|--------|
| Sudden spike after deploy | Code regression | Revert or hotfix |
| Gradual increase over weeks | Data growth / edge cases | Investigate & fix |
| Periodic spikes (daily/weekly) | Traffic-correlated | Scale or optimize |
| Single user, repeated | User-specific data | Fix data or handle edge case |
| Third-party service errors | External dependency | Add retry/fallback |
| Connection/timeout errors | Infrastructure | Check resources, scaling |

## Triage Priority Matrix

| Severity | Frequency | Priority | Action |
|----------|-----------|----------|--------|
| User-facing | High (100+/day) | P0 | Fix immediately |
| User-facing | Low (<10/day) | P1 | Fix this sprint |
| Background job | High | P1 | Fix this sprint |
| Background job | Low | P2 | Backlog |
| Dev/staging only | Any | P3 | Fix when convenient |
