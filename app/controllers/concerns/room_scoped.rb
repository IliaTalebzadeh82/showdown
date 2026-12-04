# Loads the room from the URL and knows which seat (if any) this browser holds.
# A seat is remembered in a signed, permanent cookie per room, so a page reload
# or a closed laptop lid doesn't lose your place.
module RoomScoped
  extend ActiveSupport::Concern

  included do
    before_action :set_room
    helper_method :current_participant, :can_control?
  end

  def self.seat_cookie_for(room) = :"seat_#{room.slug}"

  private
    def set_room
      @room = Room.find_by!(slug: params[:room_slug] || params[:slug])
    end

    def current_participant
      return @current_participant if defined?(@current_participant)
      @current_participant = @room.participants.find_by(id: cookies.signed[seat_cookie])
    end

    def can_control? = @room.controllable_by?(current_participant)

    def take_seat(participant)
      cookies.permanent.signed[seat_cookie] = { value: participant.id, httponly: true, same_site: :lax }
      cookies.permanent[:poker_name] = participant.name
    end

    def leave_seat
      cookies.delete(seat_cookie)
    end

    def require_participant
      redirect_to room_path(@room), alert: "Join the room first." unless current_participant
    end

    # While the table is locked, only the facilitator runs the round.
    def require_control
      return if @room.controllable_by?(current_participant)
      back_to_room(alert: "The table is locked — only 👑 #{@room.facilitator.name} can do that.")
    end

    def back_to_room(**flash)
      redirect_to room_path(@room), status: :see_other, **flash
    end

    def seat_cookie = RoomScoped.seat_cookie_for(@room)
end
