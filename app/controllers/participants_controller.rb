class ParticipantsController < ApplicationController
  include RoomScoped
  before_action :require_participant, only: %i[update destroy]

  # Joining with a name that's already seated takes that seat back
  # (e.g. someone switched laptops or cleared cookies).
  def create
    attrs = params.expect(participant: %i[name spectator avatar])
    participant = @room.participants.named(attrs[:name]) || Participant.new(room: @room, name: attrs[:name])
    participant.assign_attributes(spectator: attrs[:spectator] == "1", avatar: attrs[:avatar].presence || participant.avatar)

    if participant.save
      take_seat(participant)
      cookies.permanent[:poker_avatar] = participant.avatar
      back_to_room
    else
      @participant = participant
      render :new, status: :unprocessable_entity
    end
  end

  # Your own seat only: switch voter/observer or pick another avatar.
  def update
    current_participant.update!(params.expect(participant: %i[spectator avatar]))
    cookies.permanent[:poker_avatar] = current_participant.avatar
    back_to_room
  rescue ActiveRecord::RecordInvalid
    back_to_room(alert: "That avatar isn't available.")
  end

  # Free a seat (people who left the call, etc.). You can always leave yourself;
  # removing others is a facilitator thing when the table is locked.
  def destroy
    participant = @room.participants.find_by(id: params[:id])
    return back_to_room unless participant # already gone (two people clicked ×)

    if participant == current_participant
      participant.destroy!
      leave_seat
      redirect_to root_path, status: :see_other
    elsif @room.controllable_by?(current_participant)
      participant.destroy!
      back_to_room
    else
      require_control
    end
  end
end
