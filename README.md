# ♠ Planning Poker

A small planning poker app for estimating stories in sprint planning.
Runs on one laptop, and the team joins over the office network. There is no Jira or Plane
integration: you say which story you're estimating out loud in the meeting.

## Run it

```bash
bundle install      # first time only
bin/poker           # prepares the DB and starts the server on 0.0.0.0:3000
```

Open the printed URL, create a table, and paste the **Copy link** URL into the meeting chat.
When the app is opened on `localhost`, the link already uses this machine's LAN IP.
Use `PORT=4000 bin/poker` to run it on another port.

## How a round works

1. Everyone opens the link and takes a seat. There is no seat limit. Tick **observer** for a PO or scrum master who shouldn't vote.
2. Name the story out loud. Everyone picks a card. Others see only a face-down card until reveal. Click your card again to take your vote back.
3. Anyone clicks **Reveal cards** (it pulses once everyone has voted).
4. Read the results: suggested card, average, range and distribution. Ask the lowest and highest voters to explain.
5. Click **Start new round** to clear the votes and either re-vote or move to the next story.

Other details:
- **Decks:** Fibonacci, T-shirt and Powers of 2. Switching deck clears the current votes. `?` and ☕ are never counted in the average.
- **Lost your seat?** (new browser, cleared cookies) Join again with the same name to get your seat back.
- **Someone dropped off?** Hover their name and click × to free the seat.
- Every action updates all screens live (Turbo morph refresh over Action Cable).

## Code map

| Part | Where |
| --- | --- |
| Decks, scoring (average, suggestion, consensus) | `app/models/deck.rb`, `app/models/round_result.rb` |
| Room state (reveal / new round / change deck) | `app/models/room.rb` |
| Seats & votes | `app/models/participant.rb` |
| "Which seat is mine" (signed cookie per room) | `app/controllers/concerns/room_scoped.rb` |
| UI | `app/views/rooms/*`, `app/assets/stylesheets/application.css` |

Tests: `bin/rails test`.

Note: this runs in development mode on purpose (SQLite, in-process Action Cable, any host allowed).
That is fine for a trusted local network, but don't expose it to the internet.
