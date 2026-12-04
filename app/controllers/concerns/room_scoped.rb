# Loads the room from the URL and knows which seat (if any) this browser holds.
# A seat is remembered in a signed, permanent cookie per room, so a page reload
# or a closed laptop lid doesn't lose your place.
module RoomScoped
  extend ActiveSupport::Concern

  included do
    before_action :set_room
    helper_method :current_participant
  end

  private
    def set_room
      @room = Room.find_by!(slug: params[:room_slug] || params[:slug])
    end

    def current_participant
      return @current_participant if defined?(@current_participant)
      @current_participant = @room.participants.find_by(id: cookies.signed[seat_cookie])
    end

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

    def back_to_room(**flash)
      redirect_to room_path(@room), status: :see_other, **flash
    end

    def seat_cookie = :"seat_#{@room.slug}"
end
