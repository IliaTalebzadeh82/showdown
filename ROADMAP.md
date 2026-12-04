# Roadmap

A rough list of where Planning Poker could go next. Nothing here is promised. If you'd like to work on something, open an issue first so we can agree on the approach.

## Next up

### Story import from issue trackers (Jira, Plane, …)
Bring a sprint's stories into a table, show each ticket's title, description and link while the team estimates it, and optionally write the agreed points back to the ticket.
The full design, including the provider interface, data model, per-tracker notes and a phased plan, is in **[docs/integrations.md](docs/integrations.md)**.

## Ideas

- **More trackers** on top of the integration layer: Linear, GitHub Issues/Projects, GitLab, Azure DevOps, YouTrack, and CSV import/export.
- **Custom decks:** define your own cards per table.
- **Async estimation:** vote ahead of the meeting, then reveal together.
- **Dark/light theme toggle.**
- **Internationalization:** UI strings are English-only today.
- **Production-mode packaging:** a Dockerfile and a documented setup for running behind a reverse proxy with authentication.
- **History across sessions:** browse past tables' estimates, not just stats.

## Non-goals

- User accounts or a hosted SaaS version. The app is meant to run inside a team's own network.
- Becoming a backlog or project-management tool. The tracker remains the source of truth.
