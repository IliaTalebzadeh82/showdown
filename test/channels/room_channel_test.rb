require "test_helper"

class RoomChannelTest < ActionCable::Channel::TestCase
  setup do
    @room = Room.create!(name: "Sprint")
    @alice = @room.participants.create!(name: "Alice")
    @bob = @room.participants.create!(name: "Bob")
  end

  test "subscribing marks you online, leaving marks you away" do
    stub_seat(@alice)
    subscribe slug: @room.slug
    assert subscription.confirmed?
    assert_has_stream @room.events_stream
    assert @alice.reload.online?

    unsubscribe
    assert_not @alice.reload.online?
  end

  test "unknown rooms are rejected" do
    subscribe slug: "nope"
    assert subscription.rejected?
  end

  test "tossing broadcasts to the room, only allowed emoji, never at yourself" do
    stub_seat(@alice)
    subscribe slug: @room.slug

    assert_broadcast_on(@room.events_stream, type: "toss", from: @alice.id, to: @bob.id, emoji: "🍅") do
      perform :toss, to: @bob.id, emoji: "🍅"
    end
    assert_no_broadcasts(@room.events_stream) do
      perform :toss, to: @bob.id, emoji: "💣"
      perform :toss, to: @alice.id, emoji: "🍅"
    end
  end

  test "lifecycle callbacks can't be performed by clients" do
    assert_equal Set["toss"], RoomChannel.action_methods
  end

  private
    # Stand-in for the signed seat cookie the browser would send.
    def stub_seat(participant)
      stub_connection
      connection.define_singleton_method(:participant_in) { |_room| participant }
    end
end
