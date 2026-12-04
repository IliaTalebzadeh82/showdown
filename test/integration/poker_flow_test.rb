require "test_helper"

class PokerFlowTest < ActionDispatch::IntegrationTest
  test "create a table, join, vote, reveal, save, next story" do
    post rooms_path, params: { room: { name: "Sprint 1", deck: "fibonacci" } }
    room = Room.last
    assert_redirected_to room_path(room)

    get room_path(room)
    assert_select "h2", "Take a seat"

    post room_participants_path(room), params: { participant: { name: "Alice", spectator: "0", avatar: "🦊" } }
    follow_redirect!
    assert_select ".me__name", "Alice"
    assert_select ".avatar--me", "🦊"

    patch room_path(room), params: { room: { story: "Checkout flow" } }
    patch room_vote_path(room), params: { vote: { card: "8", round: 1 } }
    assert_equal "8", room.participants.first.vote

    post reveal_room_path(room)
    follow_redirect!
    assert_select ".seat .card--revealed", "8"
    assert_select ".table__big", /8/
    assert_select ".final-form option[selected]", "8"

    # Votes are locked once revealed
    patch room_vote_path(room), params: { vote: { card: "3", round: 1 } }
    assert_equal "8", room.participants.first.vote

    post next_story_room_path(room), params: { points: "8" }
    follow_redirect!
    assert_select ".history__item", 1
    assert_select ".history__story", /Checkout flow/
    assert_nil room.reload.story

    # A click from the previous round is ignored
    patch room_vote_path(room), params: { vote: { card: "3", round: 1 } }
    assert_nil room.participants.first.vote
  end

  test "other people's votes are not in the page before reveal" do
    room = Room.create!(name: "Sprint")
    room.participants.create!(name: "Bob", vote: "13")

    post room_participants_path(room), params: { participant: { name: "Alice" } }
    get room_path(room)
    assert_select ".seat .card--facedown", 1
    assert_no_match ">13<", css_select(".seats").to_s
  end

  test "rejoining with the same name takes the seat back" do
    room = Room.create!(name: "Sprint")
    bob = room.participants.create!(name: "Bob", vote: "5")

    post room_participants_path(room), params: { participant: { name: "bob" } }
    assert_equal 1, room.participants.count
    get room_path(room)
    assert_select ".me__name", "Bob"
    assert_select ".card--selected", "5"
    assert_equal bob.id, room.participants.sole.id
  end

  test "room actions require a seat" do
    room = Room.create!(name: "Sprint")
    post reveal_room_path(room)
    assert_redirected_to room_path(room)
    assert_not room.reload.revealed?
  end

  test "a locked table only obeys the facilitator" do
    room = Room.create!(name: "Sprint")
    boss = room.participants.create!(name: "Boss", vote: "3")
    room.update!(facilitator: boss)

    post room_participants_path(room), params: { participant: { name: "Alice" } }
    post reveal_room_path(room)
    assert_not room.reload.revealed?
    post room_timer_path(room)
    assert_nil room.reload.timer_ends_at
    delete room_participant_path(room, boss)
    assert room.participants.exists?(boss.id)

    get room_path(room)
    assert_select ".table__hint", /Boss will reveal/
    assert_select "button", text: "Reveal cards", count: 0
  end

  test "timer start and stop" do
    room = Room.create!(name: "Sprint")
    post room_participants_path(room), params: { participant: { name: "Alice" } }
    post room_timer_path(room), params: { seconds: 60 }
    assert room.reload.timer_running?
    delete room_timer_path(room)
    assert_nil room.reload.timer_ends_at
  end

  test "stats page renders with and without data" do
    get stats_path
    assert_select "p", /No saved stories yet/

    room = Room.create!(name: "Sprint")
    room.estimates.create!(points: "5", deck: "fibonacci", votes: { "Ann" => "5" })
    get stats_path
    assert_select ".players td", "Ann"
  end
end
