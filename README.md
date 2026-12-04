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

1. Everyone opens the link, picks an avatar and takes a seat. There is no seat limit. Tick **observer** for a PO or scrum master who shouldn't vote.
2. Optionally type the story name in the **Estimating** field above the table.
3. Everyone picks a card, either by clicking or by typing it. Others see only a face-down card. Click your card again to take your vote back.
4. Anyone clicks **Reveal cards** (or presses `r`). There is a 3-2-1 countdown, the cards flip one by one, and confetti falls if everyone agreed.
5. If the votes are far apart, the lowest and highest cards get a 🔥, so those two explain first. Then **↻ Re-vote**, or pick the final estimate and **Save & next story**.

## Features

- **Session history** (right sidebar): every saved story with its points and number of rounds, the sprint total, and **Copy as markdown** to paste into Jira or Plane by hand.
- **Team stats** (`/stats`, 📊): a hall of fame across all sessions, matched by name. 🔮 Oracle, 🌧️ Pessimist, ☀️ Optimist, ☕ Coffee Addict, ❓ Skeptic and 🥊 Toughest story, plus a per-player table.
- **Away seats:** close the tab and your seat turns grey. Away voters don't hold up "Everyone's in!".
- **Discussion timer:** ⏱ 1:00 starts it, +30s extends it, ■ stops it. It beeps at zero.
- **Facilitator lock:** 🔓 Lock makes you 👑 facilitator. Only you can then reveal, save or re-vote, change the deck, run the timer or remove seats. It's released when you unlock or leave.
- **Throw things:** hover a teammate's seat and throw 🍅 🎯 ❤️ 🧻 at them. Every screen sees it.
- **Sounds:** synthesized, no files. The 🔊 button mutes them per browser.
- **Lost your seat?** Join again with the same name.

### Keyboard

| Key | Action |
| --- | --- |
| `0`–`9` (`1` `3` → 13), `xs` `m` `xl`… | play that card |
| `.` or `h` / `c` / `?` | ½ / ☕ / ? |
| `r` | reveal |
| `n` | save & next story |
| `v` | re-vote |
| `t` | start timer |

## Code map

| Part | Where |
| --- | --- |
| Decks, scoring (average, suggestion, consensus, outliers) | `app/models/deck.rb`, `app/models/round_result.rb` |
| Room state (reveal / re-vote / next story / deck / timer / lock) | `app/models/room.rb` |
| Seats, votes, presence | `app/models/participant.rb` |
| History & stats | `app/models/estimate.rb`, `app/models/team_stats.rb` |
| Presence + throws (websocket) | `app/channels/room_channel.rb`, `app/javascript/controllers/room_controller.js` |
| Countdown, confetti, hotkeys, timer, sounds | `app/javascript/controllers/*`, `app/javascript/lib/sounds.js` |
| "Which seat is mine" (signed cookie per room) | `app/controllers/concerns/room_scoped.rb` |
| UI | `app/views/rooms/*`, `app/assets/stylesheets/application.css` |

Tests: `bin/rails test`.

Note: this runs in development mode on purpose (SQLite, in-process Action Cable, any host allowed).
That is fine for a trusted local network, but don't expose it to the internet.
