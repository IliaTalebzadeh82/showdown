class VotesController < ApplicationController
  include RoomScoped
  before_action :require_participant

  def update
    vote = params.expect(vote: %i[card round])

    if current_participant.spectator?
      back_to_room(alert: "Observers don't vote.")
    elsif @room.revealed?
      back_to_room(alert: "Cards are already revealed — start a new round to vote again.")
    elsif vote[:round].to_i != @room.round
      back_to_room(alert: "That round is over; please vote again.") # stale click after a reset
    else
      current_participant.cast_vote!(vote[:card])
      back_to_room
    end
  rescue ActiveRecord::RecordInvalid
    back_to_room(alert: "That card isn't on this deck.")
  end
end
