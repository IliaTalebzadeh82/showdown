class RoomsController < ApplicationController
  include RoomScoped
  skip_before_action :set_room, only: %i[index create]
  before_action :require_participant, only: %i[update reveal new_round]

  def index
    @rooms = recent_rooms
    @room = Room.new(name: "Sprint planning")
  end

  def create
    @room = Room.new(params.expect(room: %i[name deck]))

    if @room.save
      redirect_to room_path(@room)
    else
      @rooms = recent_rooms
      render :index, status: :unprocessable_entity
    end
  end

  def show
    render "participants/new" unless current_participant
  end

  # Only the deck is changeable from inside the room.
  def update
    if @room.change_deck!(params.expect(room: [ :deck ])[:deck])
      back_to_room
    else
      back_to_room(alert: "Unknown deck.")
    end
  rescue ActiveRecord::RecordInvalid
    back_to_room(alert: "Unknown deck.")
  end

  def reveal
    @room.reveal!
    back_to_room
  end

  def new_round
    @room.new_round!
    back_to_room
  end

  private
    def recent_rooms = Room.includes(:participants).order(updated_at: :desc).limit(12)
end
