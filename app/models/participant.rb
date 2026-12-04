class Participant < ApplicationRecord
  AVATARS = %w[🦊 🐼 🐸 🦉 🐙 🦄 🐯 🐨 🐵 🦁 🐧 🐢 🦖 🐝 🐳 🦕 🤖 👾 🧙 🥷 🧑‍🚀 🦸 🐲 🍕].freeze

  belongs_to :room
  broadcasts_refreshes_to :room

  normalizes :name, with: -> { it.squish }

  validates :name, presence: true, length: { maximum: 30 },
                   uniqueness: { scope: :room_id, case_sensitive: false }
  validates :avatar, inclusion: { in: AVATARS }, allow_nil: true
  validate :vote_is_on_the_deck

  before_create { self.avatar ||= AVATARS.sample }

  def self.named(name)
    where("LOWER(name) = ?", name.to_s.squish.downcase).first
  end

  def voted? = vote.present?
  def online? = online_count.positive?
  def facilitator? = room.facilitator_id == id

  # Casting the same card again takes it back.
  def cast_vote!(card)
    update!(vote: vote == card ? nil : card)
  end

  def spectator=(value)
    super
    self.vote = nil if spectator?
  end

  # Presence is counted per open tab (websocket subscription).
  # update_counters is atomic and skips callbacks, so we refresh the room explicitly.
  def went_online! = change_presence(+1)
  def went_offline! = change_presence(-1)

  private
    def change_presence(delta)
      self.class.update_counters(id, online_count: delta)
      self.class.where(id: id, online_count: ...0).update_all(online_count: 0) # never below zero
      room.broadcast_refresh_later
    end

    def vote_is_on_the_deck
      errors.add(:vote, "is not on this deck") if vote.present? && !room.card_deck.include?(vote)
    end
end
