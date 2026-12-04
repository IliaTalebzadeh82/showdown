# The facilitator lock: whoever locks the table runs reveal / rounds / deck / timer
# until they unlock it or leave.
class FacilitatorsController < ApplicationController
  include RoomScoped
  before_action :require_participant, :require_control

  def create
    @room.update!(facilitator: current_participant)
    back_to_room(notice: "Table locked — you're the facilitator 👑")
  end

  def destroy
    @room.update!(facilitator: nil)
    back_to_room(notice: "Table unlocked — anyone can run the round.")
  end
end
