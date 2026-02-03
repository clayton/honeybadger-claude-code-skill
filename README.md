# Honeybadger Claude Code Skill

A [Claude Code](https://docs.anthropic.com/en/docs/claude-code) skill for querying and investigating [Honeybadger](https://www.honeybadger.io/) error data directly from your terminal.

## What it does

- List projects and fault summaries
- Search and filter faults by environment, error class, component, status, and more
- View individual error occurrences with full backtraces and request context
- Analyze fault trends over time with ASCII bar charts
- Correlate errors with deployments
- Resolve, ignore, or assign faults

## Install

Clone this repo into your Claude Code skills directory:

```bash
git clone https://github.com/clayton/honeybadger-claude-code-skill.git ~/.claude/skills/honeybadger
```

Add your Honeybadger auth token to `~/.claude/.env`:

```bash
echo "HONEYBADGER_AUTH_TOKEN=your_token_here" >> ~/.claude/.env
```

You can find your token in Honeybadger under **User Settings > Authentication**.

## Usage

Once installed, Claude Code will automatically use this skill when you ask about Honeybadger errors. Examples:

- "What errors are happening in production right now?"
- "Show me the most frequent unresolved faults"
- "What's the backtrace for that NoMethodError?"
- "Did the last deploy introduce any new errors?"
- "Resolve fault 12345"

## Scripts

| Script | Description |
|--------|-------------|
| `list-projects.sh` | List all projects with fault counts |
| `list-faults.sh` | Search/filter faults with Honeybadger query syntax |
| `get-fault.sh` | Get detailed info on a single fault |
| `list-notices.sh` | View individual occurrences (backtraces, request data) |
| `fault-summary.sh` | Fault counts by status and environment |
| `fault-trend.sh` | Occurrence trend as an ASCII bar chart |
| `list-deploys.sh` | List deployments for a project |
| `update-fault.sh` | Resolve, ignore, or assign a fault |

## Search syntax

The `list-faults.sh` script supports Honeybadger's search syntax via `--query`:

```bash
# Unresolved production errors
--query "environment:production -is:resolved"

# Specific error class
--query "class:NoMethodError"

# Combine filters
--query "environment:production -is:resolved class:ActiveRecord::ConnectionNotEstablished"
```

| Filter | Example |
|--------|---------|
| Environment | `environment:production` |
| Error class | `class:NoMethodError` |
| Component | `component:UsersController` |
| Action | `action:show` |
| Tag | `tag:critical` |
| Status | `is:resolved` / `-is:resolved` / `is:ignored` / `is:assigned` |
| Free text | `connection refused` |

## Requirements

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code)
- `curl` and `jq`
- A Honeybadger account and auth token

## API rate limit

Honeybadger allows 360 requests/hour. The scripts use conservative defaults to stay within this limit.

## License

MIT
