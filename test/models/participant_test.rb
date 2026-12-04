require "test_helper"

class ParticipantTest < ActiveSupport::TestCase
  setup { @room = Room.create!(name: "Sprint") }

  test "names are unique per room, case-insensitively" do
    @room.participants.create!(name: "Alice")
    assert_not @room.participants.build(name: " alice ").valid?
    assert Room.create!(name: "Other").participants.build(name: "Alice").valid?
  end

  test "gets a random avatar, only from the list" do
    p = @room.participants.create!(name: "Alice")
    assert_includes Participant::AVATARS, p.avatar
    assert_not p.update(avatar: "💀")
  end

  test "votes must be on the room's deck" do
    p = @room.participants.create!(name: "Alice")
    assert_raises(ActiveRecord::RecordInvalid) { p.cast_vote!("XL") }
  end

  test "casting the same card again takes it back" do
    p = @room.participants.create!(name: "Alice")
    p.cast_vote!("5")
    assert_equal "5", p.vote
    p.cast_vote!("5")
    assert_nil p.vote
  end

  test "becoming an observer drops the vote" do
    p = @room.participants.create!(name: "Alice", vote: "5")
    p.update!(spectator: true)
    assert_nil p.vote
  end

  test "presence counts tabs and never goes negative" do
    p = @room.participants.create!(name: "Alice")
    2.times { p.went_online! }
    assert p.reload.online?
    3.times { p.went_offline! }
    assert_equal 0, p.reload.online_count
  end
end
