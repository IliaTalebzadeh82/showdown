# One subscription per open room tab. It does two things:
# - presence: a seat looks "away" when none of its tabs are connected;
# - tosses: fun projectiles that are broadcast, never stored.
class RoomChannel < ApplicationCable::Channel
  THROWABLES = %w[🍅 🎯 ❤️ 🧻].freeze

  # The only action clients may perform.
  # (Not named `throw`: that would shadow Kernel#throw, which callbacks rely on.)
  def toss(data)
    target = @room.participants.find_by(id: data["to"])
    return unless participant && target && target != participant && THROWABLES.include?(data["emoji"])

    ActionCable.server.broadcast(@room.events_stream,
      { type: "toss", from: participant.id, to: target.id, emoji: data["emoji"] })
  end

  private
    # Private so clients can't `perform("unsubscribed")`; Action Cable calls them itself.
    def subscribed
      @room = Room.find_by(slug: params[:slug])
      return reject unless @room

      stream_from @room.events_stream
      @participant_id = connection.participant_in(@room)&.tap(&:went_online!)&.id
    end

    def unsubscribed
      participant&.went_offline!
    end

    # Re-read each time: the seat may have been removed since we subscribed.
    def participant = @participant_id && @room&.participants&.find_by(id: @participant_id)
end
