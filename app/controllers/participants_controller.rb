class ParticipantsController < ApplicationController
  include RoomScoped
  before_action :require_participant, only: %i[update destroy]

  # Joining with a name that's already seated takes that seat back
  # (e.g. someone switched laptops or cleared cookies).
  def create
    attrs = params.expect(participant: %i[name spectator])
    participant = @room.participants.named(attrs[:name]) || Participant.new(room: @room, name: attrs[:name])
    participant.spectator = attrs[:spectator] == "1"
    participant.vote = nil if participant.spectator?

    if participant.save
      take_seat(participant)
      back_to_room
    else
      @participant = participant
      render :new, status: :unprocessable_entity
    end
  end

  # Toggle between voter and observer (your own seat only).
  def update
    current_participant.toggle_spectator!
    back_to_room
  end

  # Anyone at the table can free a seat (people who left the call, etc.).
  def destroy
    # Already gone (two people clicked ×)? Nothing to do.
    if (participant = @room.participants.find_by(id: params[:id]))
      participant.destroy!
      leave_seat if participant == current_participant
    end
    back_to_room
  end
end
