require "test_helper"

class RoomTest < ActiveSupport::TestCase
  setup do
    @room = Room.create!(name: "Sprint", story: "Login page")
    @alice = @room.participants.create!(name: "Alice", vote: "3", online_count: 1)
    @bob = @room.participants.create!(name: "Bob", online_count: 1)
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

  test "voters who are away don't hold up the round" do
    @bob.update!(online_count: 0)
    assert @room.reload.everyone_voted?
  end

  test "re-vote keeps the story and counts the extra round" do
    @room.reveal!
    @room.revote!
    assert_not @room.revealed?
    assert_equal [ 2, 2, "Login page" ], [ @room.round, @room.voting_rounds, @room.story ]
    assert_nil @alice.reload.vote
  end

  test "next story records the estimate and resets the story" do
    @bob.update!(vote: "5")
    @room.reveal!
    @room.revote!
    @alice.reload.update!(vote: "5")
    @bob.reload.update!(vote: "5")
    @room.reload.reveal!

    assert_difference -> { @room.estimates.count } do
      @room.next_story!("5")
    end
    estimate = @room.estimates.last
    assert_equal [ "Login page", "5", 2, true ], [ estimate.story, estimate.points, estimate.rounds, estimate.consensus ]
    assert_equal({ "Alice" => "5", "Bob" => "5" }, estimate.votes)
    assert_equal [ nil, 1 ], [ @room.story, @room.voting_rounds ]
  end

  test "next story without points records nothing; bad points are rejected" do
    assert_no_difference(-> { Estimate.count }) { @room.next_story!("") }
    assert_raises(ActiveRecord::RecordInvalid) { @room.next_story!("☕") }
  end

  test "history totals and markdown" do
    @room.estimates.create!(story: "A", points: "3", deck: "fibonacci")
    @room.estimates.create!(story: nil, points: "½", deck: "fibonacci")
    assert_equal 3.5, @room.total_points
    assert_includes @room.history_markdown, "| 1 | A | 3 | 1 |"
    assert_includes @room.history_markdown, "**Total: 3.5 points**"
  end

  test "changing deck clears votes; unknown decks are rejected" do
    @room.change_deck!("tshirt")
    assert_equal "tshirt", @room.reload.deck
    assert_nil @alice.reload.vote
    assert_raises(ActiveRecord::RecordInvalid) { @room.change_deck!("tarot") }
  end

  test "timer starts, extends and is capped" do
    freeze_time do
      @room.add_time!(60)
      assert_equal 60, @room.timer_remaining
      @room.add_time!(30)
      assert_equal 90, @room.timer_remaining
      @room.add_time!(1.hour)
      assert_equal Room::TIMER_MAX.to_i, @room.timer_remaining
    end
  end

  test "facilitator lock" do
    assert @room.controllable_by?(@bob)
    @room.update!(facilitator: @alice)
    assert @room.controllable_by?(@alice)
    assert_not @room.controllable_by?(@bob)

    @alice.destroy!
    assert_not @room.reload.locked?, "lock is released when the facilitator leaves"
  end
end
