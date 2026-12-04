require "socket"

module RoomsHelper
  # The link to hand out in the meeting. If you opened the app on localhost,
  # swap in this machine's LAN address so the link works for teammates too.
  def invite_url(room)
    url = room_url(room)
    return url unless request.host.in?(%w[localhost 127.0.0.1 ::1])

    lan_ip = Socket.ip_address_list.find { it.ipv4_private? }&.ip_address
    lan_ip ? url.sub(request.host, lan_ip) : url
  end

  def seat_card_state(room, participant)
    if room.revealed? && participant.voted? then "revealed"
    elsif participant.voted? then "facedown"
    else "empty"
    end
  end

  def deck_options
    Deck.all.map { [ "#{it.name}  (#{it.estimate_cards.first(5).join(' ')}…)", it.key ] }
  end
end
