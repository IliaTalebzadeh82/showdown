class EstimatesController < ApplicationController
  include RoomScoped
  before_action :require_participant, :require_control

  def destroy
    @room.estimates.find_by(id: params[:id])&.destroy!
    back_to_room
  end
end
