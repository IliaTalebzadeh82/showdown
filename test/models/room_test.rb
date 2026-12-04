require "test_helper"

class RoomTest < ActiveSupport::TestCase
  setup do
    @room = Room.create!(name: "Sprint")
    @alice = @room.participants.create!(name: "Alice", vote: "3")
    @bob = @room.participants.create!(name: "Bob")
    @po = @room.participants.create!(name: "PO", spectator: true)
  end

  test "gets a short url slug" do
    assert_match(/\A[a-z0-9]{8}\z/, @room.slug)
    assert_equal @room.slug, @room.to_param
  end

  test "observers are not counted as voters" do
    assert_equal [ @alice, @bob ], @room.voters
    assert_equal 1, @room.voted_count
    assert_not @room.everyone_voted?
  end

  test "new round clears votes and bumps the round" do
    @room.reveal!
    @room.new_round!
    assert_not @room.revealed?
    assert_equal 2, @room.round
    assert_nil @alice.reload.vote
  end

  test "changing deck clears votes; unknown decks are rejected" do
    @room.change_deck!("tshirt")
    assert_equal "tshirt", @room.reload.deck
    assert_nil @alice.reload.vote
    assert_raises(ActiveRecord::RecordInvalid) { @room.change_deck!("tarot") }
  end
end
