# Contributing

Thanks for wanting to help! Planning Poker is deliberately small and readable, and contributions that keep it that way are the most welcome.

## Ground rules

- **Open an issue first** for anything bigger than a bug fix or a small polish, so we can agree on the approach before you spend time on it.
- **Keep it simple.** No new runtime services (Redis, Node build, etc.) and no new gems unless they clearly earn their place.
- **The tracker is the source of truth.** This app estimates stories; it doesn't manage them (see [ROADMAP.md](ROADMAP.md) for non-goals).
- Be kind. See the [Code of Conduct](CODE_OF_CONDUCT.md).

## Getting set up

```bash
bundle install
bin/rails db:prepare
bin/rails server          # or bin/poker to listen on your LAN
```

To try the real-time features, open the same table in two browsers, or in a normal and a private window, so each one gets its own seat.

## Before you open a pull request

```bash
bin/rails test     # must pass
bin/rubocop        # must be clean (rubocop-rails-omakase style)
```

- Add or update tests for behaviour changes: models in `test/models`, request flows in `test/integration`, the WebSocket channel in `test/channels`.
- For UI changes, include a before/after screenshot in the PR.
- Keep pull requests focused: one feature or fix per PR.
- Update `CHANGELOG.md` under **Unreleased**.

## Where things live

See the "How it works" table in the [README](README.md#how-it-works). In short:
- Game rules and scoring: `app/models/`
- Real-time: Turbo morph refreshes (`broadcasts_refreshes`) plus `app/channels/room_channel.rb`
- Client behaviour: small Stimulus controllers in `app/javascript/controllers/`
- Styling: one plain CSS file, `app/assets/stylesheets/application.css`

## Working on tracker integrations

Read [docs/integrations.md](docs/integrations.md) first. It describes the provider interface and the phased plan. Never commit real API tokens or unscrubbed API responses.

## Reporting security issues

Please don't open a public issue. See [SECURITY.md](SECURITY.md).
