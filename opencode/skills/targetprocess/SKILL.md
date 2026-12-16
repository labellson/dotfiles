---
name: targetprocess
description: Use when querying or modifying TargetProcess entities (UserStory, Bug, Task, Feature, Epic, Project, Release, Iteration, Team, User) via the REST API v1. Invoke for "TargetProcess", "TP", "user story", "bug", "feature", "epic" lookups/updates, or any task mentioning TP_URL / TP_PAT_TOKEN / TP_PAT_TOKEN_FILE.
---

# TargetProcess REST API (v1)

Interact with a TargetProcess instance using `curl` + `jq` against the v1 REST API.

## Setup

These environment variables configure access:

- `TP_URL` — base URL of the instance, e.g. `https://yourcompany.tpondemand.com` (no trailing slash)
- `TP_PAT_TOKEN` — personal access token
- `TP_PAT_TOKEN_FILE` — fallback: path to a file containing the personal access token, used only when `TP_PAT_TOKEN` is unset or empty

Before any call, resolve the token (falling back to `TP_PAT_TOKEN_FILE`), then verify both values are present and fail loudly if not:

```bash
if [ -z "${TP_PAT_TOKEN:-}" ] && [ -n "${TP_PAT_TOKEN_FILE:-}" ]; then
  [ -r "$TP_PAT_TOKEN_FILE" ] || { echo "TP_PAT_TOKEN_FILE is not readable: $TP_PAT_TOKEN_FILE" >&2; return 1 2>/dev/null || exit 1; }
  TP_PAT_TOKEN=$(tr -d '[:space:]' < "$TP_PAT_TOKEN_FILE")
fi
: "${TP_URL:?TP_URL is not set}"
: "${TP_PAT_TOKEN:?TP_PAT_TOKEN is not set (and no usable TP_PAT_TOKEN_FILE)}"
```

Never `cat` the token file or print its contents; only read it into the variable as above.

**Authentication: use the `access_token` query parameter, NOT an `Authorization: Bearer` header.** On some instances the Bearer header fails with `MixedAuthentication was unable to authenticate the user`, while `access_token=<PAT>` works.

Define these helpers once per shell session. They pass the token via a curl config on a process-substitution fd, so it never appears in `ps` output or in the command text:

```bash
# GET: tp <path> [extra curl args, e.g. --data-urlencode "include=[Id,Name]"]
tp() {
  local path=$1; shift
  curl -sS -G -H "Accept: application/json" \
    -K <(printf 'data-urlencode = "access_token=%s"\n' "$TP_PAT_TOKEN") \
    --data-urlencode "format=json" "$TP_URL$path" "$@"
}

# POST (create/update): tp_post <path> '<json body>'
tp_post() {
  local path=$1 body=$2 t
  t=$(jq -rn --arg t "$TP_PAT_TOKEN" '$t|@uri')
  curl -sS -X POST -H "Content-Type: application/json" -H "Accept: application/json" \
    -K <(printf 'url = "%s%s?format=json&access_token=%s"\n' "$TP_URL" "$path" "$t") \
    -d "$body"
}
```

All examples below use `tp` / `tp_post`. Raw equivalent (token visible in the command): `curl -sS -G "$TP_URL/api/v1/UserStories/1" --data-urlencode "access_token=$TP_PAT_TOKEN" --data-urlencode "format=json"`.

**Never print or log `$TP_PAT_TOKEN`, and never echo a full request URL** (it contains the token). When showing a command to the user, keep the literal variable reference, not the expanded value.

## Entity endpoints (plural)

| Entity        | Endpoint          |
|---------------|-------------------|
| User Story    | `/api/v1/UserStories` |
| Bug           | `/api/v1/Bugs` |
| Task          | `/api/v1/Tasks` |
| Feature       | `/api/v1/Features` |
| Epic          | `/api/v1/Epics` |
| Project       | `/api/v1/Projects` |
| Release       | `/api/v1/Releases` |
| Iteration (sprint) | `/api/v1/Iterations` |
| Team          | `/api/v1/Teams` |
| User          | `/api/v1/Users` |
| Comment       | `/api/v1/Comments` |
| Any assignable (mixed types) | `/api/v1/Assignables` |
| Generic (any entity type)   | `/api/v1/EntityStates`, `/api/v1/Priorities`, `/api/v1/Severities`, etc. |

## Reading / querying

### Get a single entity by id

```bash
tp /api/v1/UserStories/12345 \
  --data-urlencode "include=[Id,Name,EntityState,Project,AssignedUser,Description]"
```

### List / filter with `where`

Use `-G --data-urlencode` so special characters in `where` are encoded correctly. Do not hand-build the query string.

```bash
tp /api/v1/UserStories \
  --data-urlencode "where=(EntityState.Name eq 'Open')and(Project.Id eq 5)" \
  --data-urlencode "include=[Id,Name,EntityState,AssignedUser]" \
  --data-urlencode "orderByDesc=CreateDate" \
  --data-urlencode "take=100"
```

Common `where` fragments:

- Text search: `Name contains 'login bug'`
- By id list: `Id in (101,102,103)`
- By state: `EntityState.Name eq 'In Progress'`
- By project: `Project.Id eq 5` or `Project.Name eq 'Acme'`
- Assigned to a user: `AssignedUser.Login eq 'jdoe'`
- Combine: wrap each clause in parens and join with `and`/`or`: `(Project.Id eq 5)and(EntityState.Name ne 'Done')`

Other useful params:

- `include=[...]` — fields/relations to return (always specify; default payload is large)
- `take` — page size, max 1000 (default 25)
- `skip` — offset for manual paging
- `orderBy` / `orderByDesc` — sort field

### Pagination

The response includes a `Next` key with a ready-to-use URL (token-less; add `access_token` again, e.g. via `tp`/`tp_post` or by passing the URL's path+query to `tp`) when more pages exist:

```bash
jq -r '.Next' response.json
```

Loop until `.Next` is null/absent.

### Useful jq filters

```bash
# id, name, state in a compact table
tp ... | jq -r '.Items[] | [.Id, .Name, .EntityState.Name] | @tsv'

# just names of your open stories
tp ... | jq -r '.Items[].Name'
```

## Creating entities

`POST` a JSON body to the plural endpoint. Minimum required fields vary by entity but `Name` and `Project` are almost always required.

```bash
tp_post /api/v1/UserStories '{
  "Name": "Add dark mode toggle",
  "Project": { "Id": 5 },
  "Description": "<p>Implement a dark mode toggle in settings.</p>"
}'
```

## Updating entities

v1 uses `POST` (not `PATCH`/`PUT`) to the singular resource with a partial body — only send fields that change.

```bash
tp_post /api/v1/UserStories/12345 '{ "Name": "Updated title" }'
```

### Change state

Look up the target state id first (state ids are per-process/per-entity-type):

```bash
tp /api/v1/EntityStates \
  --data-urlencode "where=(Name eq 'Done')and(EntityType.Name eq 'UserStory')" \
  --data-urlencode "include=[Id,Name,Process]"
```

Then:

```bash
tp_post /api/v1/UserStories/12345 '{ "EntityState": { "Id": 42 } }'
```

### Assign a user / set effort / set release

```bash
# Single primary assignee
tp_post /api/v1/UserStories/12345 '{ "AssignedUser": { "Id": 7 } }'

# Effort
tp_post /api/v1/UserStories/12345 '{ "Effort": 5 }'

# Release
tp_post /api/v1/UserStories/12345 '{ "Release": { "Id": 9 } }'
```

For multi-assignment (several users on one entity), use the `Assignments` relation/endpoint rather than `AssignedUser`; check `include=[Assignments]` on a sample entity first to see current shape before writing to it.

## Safety rules

- **Always show the exact command/payload to the user before executing any `POST`, `PUT`, or `DELETE`.** Get explicit confirmation for writes.
- Check the HTTP status code (add `-o response.json -w '%{http_code}\n'` to the `tp`/`tp_post` call). Non-2xx responses carry a JSON body with an `Error`/`Description` field — surface that message, don't guess.
- Never fabricate entity ids, state ids, or project ids — look them up first.
- Treat `DELETE` as destructive; confirm and double-check the id before running it.
- Don't echo `$TP_PAT_TOKEN` in output, commit messages, or logs.

## Gotchas

- Dates are returned as `/Date(1699999999000+0000)/`; convert with `date -d @$((ms/1000))` or in `jq`.
- `Description` fields are HTML, not markdown/plaintext.
- Custom fields live under `CustomFields` as an array of `{Name, Value}` — filter/update via `CustomFields[Name='X'].Value`.
- `MixedAuthentication was unable to authenticate the user` = you sent `Authorization: Bearer`. Use the `access_token` query parameter (see Setup). A genuine `401` means an invalid/expired PAT.
- `Bug with Id N not found` (or similar) may just mean the id belongs to another entity type (e.g. a UserStory). When the type is unknown, look up first: `tp /api/v1/Assignables/N --data-urlencode "include=[Id,Name,EntityType]"`.
- Mind the `404` on a collection below. A `404` on a collection usually means the plural entity name is wrong (check casing, e.g. `UserStories` not `Userstories`).
- `where`/`include` values must be URL-encoded — always use `-G --data-urlencode`, never string-concatenate into the URL.
- `take` is capped at 1000; for bulk exports, page with `skip` or follow `Next`.
