# ♠ Planning Poker

**A self-hosted planning poker app for sprint planning.** One person runs it on their laptop, the team opens a link, and you estimate stories together in real time: hidden cards, a 3‑2‑1 reveal, the outliers explain, and you move on.

No accounts, no SaaS, no tracking. It's a small Rails app you can read in an afternoon.

![Voting in progress](docs/screenshots/voting.png)

## Features

- **Live table for any team size:** everyone sees votes land (face-down) and the reveal at the same moment. There's no seat limit.
- **Reveal with a 3‑2‑1 countdown:** cards flip one by one. Confetti when everyone agrees, and 🔥 on the lowest and highest cards when they're far apart, so those two explain first.
- **Suggested estimate:** the deck card nearest the average, plus the range and a vote distribution chart.
- **Re-vote or "Save & next story":** each story's final points go into the **session history**, with the sprint total and a **copy as markdown** export.
- **Team stats & badges** across sessions: 🔮 Oracle, 🌧️ Pessimist, ☀️ Optimist, ☕ Coffee Addict, ❓ Skeptic, 🥊 Toughest story.
- **Presence:** close the tab and your seat goes grey ("away"), and stops holding up the round.
- **Facilitator lock:** 👑 one person runs reveal, re-vote, deck and timer. Everyone else just votes.
- **Discussion timer** that every screen counts down together.
- **Keyboard play:** type `1` `3` to play 13, `r` to reveal, `n` for the next story.
- **Throw 🍅 at teammates** who haven't voted yet. Everyone sees it fly.
- **Decks:** Fibonacci, T-shirt sizes and powers of 2. `?` and ☕ are never averaged.
- Observers (PO / scrum master), emoji avatars, synthesized sound effects with a mute button, and seat recovery by rejoining with the same name.

| Reveal | Team stats |
| --- | --- |
| ![Cards revealed](docs/screenshots/revealed.png) | ![Team stats](docs/screenshots/stats.png) |

## Quick start

Requirements: **Ruby 3.4** and SQLite. No Node.js, Redis or other services are needed.

```bash
git clone <this repo> planning_poker && cd planning_poker
bundle install
bin/poker
```

`bin/poker` prepares the database and starts the server on `0.0.0.0:3000`. It also prints the address teammates on your network should open. Use `PORT=4000 bin/poker` for another port.

Open it, create a table, click **Copy link** and paste the link into your meeting chat. If you opened the app on `localhost`, the copied link already uses your machine's LAN address.

> **Heads-up:** Planning Poker is built for a trusted local network (an office or a VPN). There are no accounts, and anyone with the link can join a table. Don't expose it to the internet. See [SECURITY.md](SECURITY.md).

## How a round works

1. Everyone opens the link, picks a name and avatar, and takes a seat. Tick **observer** to watch without voting.
2. Say the story out loud, or type it into the **Estimating** field above the table.
3. Everyone plays a card. Others only see that you've voted. Click your card again to take your vote back.
4. **Reveal cards** (`r`). After the countdown you get the suggestion, average, range and distribution.
5. Not aligned? The 🔥 outliers explain, then **↻ Re-vote** (`v`). Aligned? Confirm the final points and **Save & next story** (`n`).

### Keyboard

| Key | Action |
| --- | --- |
| `0`–`9`, e.g. `1` `3` → 13; `xs` `m` `xl`… | play that card |
| `.` or `h` · `c` · `?` | ½ · ☕ · ? |
| `r` | reveal |
| `v` | re-vote |
| `n` | save & next story |
| `t` | start the 1-minute timer |

## How it works

A Rails 8 app with Hotwire and no JavaScript build step.

- **Real-time:** every change to a room broadcasts a [Turbo morph refresh](https://turbo.hotwired.dev/handbook/page_refreshes) over Action Cable. Each browser re-renders *its own* view of the room, so other people's votes never reach your browser until the reveal.
- **Presence and tosses** use one small Action Cable channel (`RoomChannel`) that shares Turbo's WebSocket.
- **Identity** is a signed cookie per room that remembers your seat. There are no accounts.
- **Storage** is SQLite.

| Part | Where |
| --- | --- |
| Decks and scoring (average, suggestion, consensus, outliers) | `app/models/deck.rb`, `app/models/round_result.rb` |
| Room state (reveal, re-vote, next story, deck, timer, lock) | `app/models/room.rb` |
| Seats, votes, presence | `app/models/participant.rb` |
| History and stats | `app/models/estimate.rb`, `app/models/team_stats.rb` |
| WebSocket channel | `app/channels/room_channel.rb` |
| Countdown, confetti, hotkeys, timer, sounds | `app/javascript/controllers/`, `app/javascript/lib/sounds.js` |
| Styles (plain CSS) | `app/assets/stylesheets/application.css` |

## Development

```bash
bin/rails test     # unit, integration and channel tests
bin/rubocop        # style (rubocop-rails-omakase)
```

The app intentionally runs in the `development` environment, even for real use. That gives a single process, the in-process Action Cable adapter, and any host allowed on the LAN. If you want to run it in `production` mode, configure Action Cable (`config/cable.yml`), allowed hosts and `SECRET_KEY_BASE` yourself.

## Roadmap

The next big item is **importing stories from Jira, Plane and other trackers**: see a ticket's title, description and link on the table, and optionally write the points back. The design is in [docs/integrations.md](docs/integrations.md), and the wider list is in [ROADMAP.md](ROADMAP.md). Contributions are very welcome.

## Contributing

Bug reports, ideas and pull requests are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) and our [Code of Conduct](CODE_OF_CONDUCT.md).

## License

[MIT](LICENSE)
