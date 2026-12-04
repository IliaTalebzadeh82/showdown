# Design: importing stories from issue trackers

**Status:** proposed, not started · **Tracking:** see [ROADMAP.md](../ROADMAP.md)

Today the team names the story out loud, or types it into the "Estimating" field. This document describes how a table could instead pull stories from the team's issue tracker (Jira, Plane, and later others), show each one while it's being estimated, and optionally write the agreed points back.

> The tracker API details below were correct when this was written, but these APIs change (endpoints get renamed, old search endpoints get deprecated). Check each provider's current API docs before implementing.

## Goals

- Import a list of stories into a table from a tracker: a sprint/cycle, a saved query, or pasted ticket keys.
- Show the **current story's title, description and a link** to the ticket on the table while it's estimated.
- Keep a **story queue**: the facilitator picks and reorders what comes next.
- Record each estimate **against its ticket** in the session history and stats.
- **Optionally write the final points back** to the ticket.
- One **provider interface**, so adding a tracker means adding one adapter class and nothing else.

## Non-goals

- Two-way live sync. Imports are a snapshot you can refresh manually.
- Editing tickets beyond the story-points field.
- Per-user OAuth or accounts. A server-side token per provider is enough for a team-run app.

## User flow

1. The facilitator clicks **Import stories** in the sidebar and picks a provider and a source:
   - **Jira:** an active sprint, a board, or a JQL query (e.g. `sprint in openSprints() AND issuetype = Story`).
   - **Plane:** a project, then a cycle (Plane's sprints) or the whole backlog.
   - **Paste:** a list of ticket keys or URLs, for any configured provider.
   - **Manual:** type titles, which works with no tracker at all.
2. The stories appear as a **queue** in the sidebar: key, title, status and any existing points, in the order the facilitator drags them into.
3. Clicking a story makes it **current**. The table shows its key and title, a collapsible rendered description, and **Open in Jira/Plane ↗**.
4. **Save & next story** records the estimate on that story, and the next one in the queue becomes current.
5. If write-back is enabled, the points are pushed to the tracker. The queue shows ✓ when that worked, or the error with a retry button when it didn't.
6. **Copy as markdown** includes ticket keys and links. Team stats work exactly as they do today.

## Data model

```ruby
# A story imported into (or typed into) a room.
create_table :stories do |t|
  t.references :room, null: false, foreign_key: { on_delete: :cascade }
  t.string  :provider, null: false        # "jira", "plane", "manual"
  t.string  :external_id                  # tracker's id (Jira issue id, Plane UUID)
  t.string  :key                          # human key: "PAY-123"
  t.string  :title, null: false
  t.text    :description_html             # already sanitized
  t.string  :url
  t.string  :status
  t.string  :points_before                # what the tracker had at import
  t.integer :position, null: false
  t.string  :sync_state                   # nil / "pushed" / "failed"
  t.string  :sync_error
  t.timestamps
  t.index [ :room_id, :provider, :external_id ], unique: true
end

add_reference :rooms, :current_story, foreign_key: { to_table: :stories, on_delete: :nullify }
add_reference :estimates, :story, foreign_key: { on_delete: :nullify }
```

`Room#story` (the free-text label) stays, for tables that don't import anything.

## Provider interface

```ruby
module Providers
  # Everything a provider returns is normalized into this.
  StoryData = Data.define(:external_id, :key, :title, :description_html, :url, :status, :points)

  class Base
    def self.key        = raise NotImplementedError   # "jira"
    def self.configured? = raise NotImplementedError  # credentials present?

    # Sources the import dialog offers, e.g. [{ id: "sprint:42", label: "Sprint 42 (active)" }]
    def sources = raise NotImplementedError

    # Stories for a source, or for explicit keys/URLs.
    def fetch(source: nil, keys: nil) = raise NotImplementedError   # => [StoryData]

    # Optional. Return false from supports_write_back? to hide the toggle.
    def supports_write_back? = false
    def push_points(external_id, points) = raise NotImplementedError
  end
end
```

- Adapters live in `app/models/providers/`, and a registry (`Providers.all`) lists the configured ones.
- HTTP goes through `Net::HTTP` (or `faraday` if it earns its keep), with timeouts and one retry on 429/5xx, respecting `Retry-After`.
- Imports run in the request for small lists. For big ones, move to an Active Job and stream progress with Turbo.

## Configuration

Credentials stay on the server and never reach the browser. Use environment variables, which are simplest for a self-hosted app:

```bash
# Jira Cloud
JIRA_URL=https://your-team.atlassian.net
JIRA_EMAIL=bot@example.com
JIRA_API_TOKEN=...
JIRA_POINTS_FIELD=customfield_10016     # differs per Jira site, see below

# Plane (cloud or self-hosted)
PLANE_URL=https://api.plane.so          # or your self-hosted URL
PLANE_API_KEY=...
PLANE_WORKSPACE=your-workspace-slug

POKER_WRITE_BACK=false                  # global kill switch; also a per-table toggle
```

A provider whose variables are missing simply doesn't show up in the import dialog.

## Provider notes

### Jira Cloud
- **Auth:** basic auth with an account email and an [API token](https://id.atlassian.com/manage-profile/security/api-tokens). Use a bot account whose access is limited to the relevant projects.
- **Search:** REST API v3, JQL search (`/rest/api/3/search/jql`, the newer endpoint that replaces `/rest/api/3/search`). Ask only for the fields you need: `summary,description,status,<points field>`.
- **Sprints:** Agile API, `/rest/agile/1.0/board/{boardId}/sprint?state=active,future` and `/rest/agile/1.0/sprint/{sprintId}/issue`.
- **Description** is in **Atlassian Document Format** (JSON), not HTML. Either convert ADF to HTML ourselves (paragraphs, lists, code, links and mentions cover most of it), or request `expand=renderedFields` and use Jira's rendered HTML. Sanitize the result either way (see Security).
- **Story points** are a *custom field*, and its id varies per site (often `customfield_10016`, "Story point estimate", on team-managed projects). Hence `JIRA_POINTS_FIELD`. Better: detect it via `/rest/api/3/field` and let the admin confirm.
- **Write-back:** `PUT /rest/api/3/issue/{key}` with `{ "fields": { "<points field>": 5 } }`. It needs edit permission, and the field must be on the issue's edit screen. Non-numeric decks (T-shirt sizes) can't be written to a number field, so disable write-back for them or map them (S=2, M=3, …).
- Jira Server/Data Center has similar APIs (v2) with personal access tokens. That's a separate adapter if anyone needs it.

### Plane
- **Auth:** an `X-API-Key` header with a workspace API token. The same API works for Plane Cloud and self-hosted, with a different base URL.
- **Data:** `/api/v1/workspaces/{slug}/projects/`, then the project's work items (Plane renamed "issues" to "work items", and both paths may exist depending on version) and cycles (`/cycles/`, with the cycle's items under it).
- **Description:** work items carry `description_html`. Sanitize it before rendering.
- **Points:** Plane estimates are configured per project, and a work item stores a reference (`estimate_point`) to one of the project's estimate values, not a raw number. Write-back therefore means fetching the project's estimate points and mapping our card ("5") to the matching estimate-point id. If there's no match, report it instead of guessing.
- **Links:** build the browser URL from workspace, project and sequence id (e.g. `PAY-123`), using the web host rather than the API host.

### Later: Linear, GitHub, GitLab, Azure DevOps, YouTrack, CSV
Each one is a new `Providers::*` class. Linear (GraphQL, has an `estimate` field) and GitHub Projects (GraphQL, custom number fields) are the most requested candidates. A CSV adapter (import `key,title,url`; export results) also covers any tracker without an API.

## Security

- **Sanitize every description** with Rails' safe-list sanitizer (`sanitize(html, tags: …, attributes: …)`) before storing it. Tracker content is user-generated, and descriptions are rendered to every participant.
- Links open with `rel="noopener noreferrer"` and only allow `http`/`https`.
- Tokens are read from ENV only. Never render or log them, and filter them from request logs.
- Write-back is **off by default**, has a per-table toggle, and is only available to the facilitator when the table is locked.
- The app's general threat model still applies: run it on a trusted network (see [SECURITY.md](../SECURITY.md)). Importing tracker data makes that more important, because table links show ticket descriptions to anyone who can reach the app.

## Testing

- Record real API responses (scrubbed of tokens and company data) as JSON fixtures under `test/fixtures/files/providers/`, and stub HTTP with [WebMock](https://github.com/bblimke/webmock).
- Unit-test each adapter's normalization to `StoryData`, including ADF→HTML for Jira and estimate-point mapping for Plane.
- Integration-test the flow with a fake provider: import → current story → save & next → estimate linked → write-back called.

## Phased plan

1. **Story queue with a Manual provider.** Add the `Story` model, the queue UI, the current story on the table, and history/markdown linked to stories. This is useful on its own and builds the UI and data model without any API work.
2. **Jira, read-only.** Sources (sprints, JQL), fetch, ADF rendering, links.
3. **Plane, read-only.** Projects and cycles, fetch, links.
4. **Write-back** for both, behind the toggle, with per-story sync status and retry.
5. **More providers and a CSV adapter.**

Each phase is a separate pull request and can ship on its own.

## Open questions

- Should a queue survive across tables (a "sprint" object), or stay per table as proposed?
- How should non-numeric decks map to tracker number fields: a configurable mapping per deck, or no write-back at all?
- Should observers see full descriptions, or only titles, when a table is used with external guests?
