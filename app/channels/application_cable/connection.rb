module ApplicationCable
  class Connection < ActionCable::Connection::Base
    # The participant this browser holds in the given room (same cookie the controllers use).
    def participant_in(room)
      room.participants.find_by(id: cookies.signed[RoomScoped.seat_cookie_for(room)])
    end
  end
end
