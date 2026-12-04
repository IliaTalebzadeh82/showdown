class RoomsController < ApplicationController
  include RoomScoped
  skip_before_action :set_room, only: %i[index create]
  before_action :require_participant, :require_control, only: %i[update reveal revote next_story]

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
    return render "participants/new" unless current_participant
    @result = @room.result if @room.revealed?
  end

  # From inside the room you can change the deck or the story label.
  def update
    attrs = params.expect(room: %i[deck story])
    @room.change_deck!(attrs[:deck]) if attrs.key?(:deck)
    @room.update!(story: attrs[:story]) if attrs.key?(:story)
    back_to_room
  rescue ActiveRecord::RecordInvalid => e
    back_to_room(alert: e.record.errors.full_messages.to_sentence)
  end

  def reveal
    @room.reveal!
    back_to_room
  end

  def revote
    @room.revote!
    back_to_room
  end

  # params[:points] blank = move on without recording.
  def next_story
    @room.next_story!(params[:points])
    back_to_room
  rescue ActiveRecord::RecordInvalid
    back_to_room(alert: "Pick a card from this deck as the final estimate.")
  end

  private
    def recent_rooms = Room.includes(:participants).order(updated_at: :desc).limit(12)
end
