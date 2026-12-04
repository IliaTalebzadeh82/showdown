require "test_helper"

class PokerFlowTest < ActionDispatch::IntegrationTest
  test "create a table, join, vote, reveal, new round" do
    post rooms_path, params: { room: { name: "Sprint 1", deck: "fibonacci" } }
    room = Room.last
    assert_redirected_to room_path(room)

    get room_path(room)
    assert_select "h2", "Take a seat"

    post room_participants_path(room), params: { participant: { name: "Alice", spectator: "0" } }
    follow_redirect!
    assert_select ".me__name", "Alice"

    patch room_vote_path(room), params: { vote: { card: "8", round: 1 } }
    assert_equal "8", room.participants.first.vote

    post reveal_room_path(room)
    follow_redirect!
    assert_select ".seat .card--revealed", "8"
    assert_select ".table__big", /8/

    # Votes are locked once revealed
    patch room_vote_path(room), params: { vote: { card: "3", round: 1 } }
    assert_equal "8", room.participants.first.vote

    post new_round_room_path(room)
    assert_equal 2, room.reload.round
    assert_nil room.participants.first.vote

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
end
