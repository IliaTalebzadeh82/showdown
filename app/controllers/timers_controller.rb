class TimersController < ApplicationController
  include RoomScoped
  before_action :require_participant, :require_control

  # Starts (or extends) the discussion timer.
  def create
    @room.add_time!(params.fetch(:seconds, 60))
    back_to_room
  end

  def destroy
    @room.stop_timer!
    back_to_room
  end
end
