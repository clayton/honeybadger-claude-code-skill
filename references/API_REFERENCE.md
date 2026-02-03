# Honeybadger API Reference

Base URL: `https://app.honeybadger.io/v2`
Auth: HTTP Basic with token as username, empty password.
Rate limit: 360 requests/hour.

## Projects

### List Projects
```
GET /v2/projects
```
Response: `{ "results": [{ "id", "name", "fault_count", "unresolved_fault_count", "environments": [{"name"}], ... }], "links": {} }`

### Get Project
```
GET /v2/projects/{project_id}
```

## Faults (Errors)

### List Faults
```
GET /v2/projects/{project_id}/faults
```
Parameters:
- `q` -- Search query (see Search Syntax below)
- `order` -- `recent` (default) or `frequent`
- `limit` -- Results per page (default 25, max 100)
- `occurred_after` -- ISO 8601 datetime
- `occurred_before` -- ISO 8601 datetime

Response fields: `id`, `klass`, `message`, `component`, `action`, `environment`, `resolved`, `ignored`, `notices_count`, `last_notice_at`, `created_at`, `tags`, `assignee`, `url`

### Get Fault
```
GET /v2/projects/{project_id}/faults/{fault_id}
```

### Fault Summary
```
GET /v2/projects/{project_id}/faults/summary
```
Response: `{ "active", "resolved", "ignored", "environments": { "production": N, ... } }`

### Update Fault
```
PUT /v2/projects/{project_id}/faults/{fault_id}
```
Body (JSON):
- `resolved` -- boolean
- `ignored` -- boolean
- `assignee_id` -- integer (team member ID)

### Add Comment to Fault
```
POST /v2/projects/{project_id}/faults/{fault_id}/comments
```
Body: `{ "comment": { "body": "text" } }`

### List Fault Comments
```
GET /v2/projects/{project_id}/faults/{fault_id}/comments
```

## Notices (Occurrences)

### List Notices
```
GET /v2/projects/{project_id}/faults/{fault_id}/notices
```
Parameters:
- `limit` -- Results per page (default 25)
- `created_after` -- ISO 8601 datetime
- `created_before` -- ISO 8601 datetime

Response fields: `id`, `message`, `created_at`, `request` (url, params, cgi_data, context, session), `backtrace` (file, number, method), `environment`

### Get Notice
```
GET /v2/projects/{project_id}/faults/{fault_id}/notices/{notice_id}
```

## Occurrences (Time Series)

### Fault Occurrences Over Time
```
GET /v2/projects/{project_id}/faults/{fault_id}/occurrences
```
Parameters:
- `period` -- `hour`, `day` (default), `week`, `month`

Response: Array of `{ "date", "count" }`

## Affected Users

### List Affected Users
```
GET /v2/projects/{project_id}/faults/{fault_id}/affected_users
```

## Deploys

### List Deploys
```
GET /v2/projects/{project_id}/deploys
```
Parameters:
- `environment` -- Filter by environment name
- `limit` -- Results per page (default 25)
- `created_after` -- ISO 8601 datetime
- `created_before` -- ISO 8601 datetime

Response fields: `id`, `revision`, `environment`, `local_username`, `repository`, `created_at`

## Environments

### List Environments
```
GET /v2/projects/{project_id}/environments
```

## Team Members

### List Team Members
```
GET /v2/projects/{project_id}/team_members
```
Useful for finding `assignee_id` values.

## Search Syntax

The `q` parameter on fault listing supports:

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

Combine filters with spaces: `environment:production -is:resolved class:ActiveRecord::ConnectionNotEstablished`

## Pagination

List endpoints return paginated results:
```json
{
  "results": [...],
  "links": {
    "self": "https://...",
    "next": "https://...",
    "prev": "https://..."
  }
}
```
Follow `links.next` to get the next page. The `api.sh` `paginate()` function handles this automatically (max 5 pages by default).

## Error Responses

```json
{ "error": "Unauthorized" }
{ "error": "Not Found" }
{ "error": "Rate limit exceeded" }
```

HTTP status codes: 200 OK, 201 Created, 401 Unauthorized, 404 Not Found, 422 Unprocessable Entity, 429 Rate Limited.
