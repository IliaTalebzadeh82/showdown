class Participant < ApplicationRecord
  belongs_to :room
  broadcasts_refreshes_to :room

  normalizes :name, with: -> { it.squish }

  validates :name, presence: true, length: { maximum: 30 },
                   uniqueness: { scope: :room_id, case_sensitive: false }
  validate :vote_is_on_the_deck

  def self.named(name)
    where("LOWER(name) = ?", name.to_s.squish.downcase).first
  end

  def voted? = vote.present?

  def initials = name.split.first(2).map { it[0] }.join.upcase

  # Casting the same card again takes it back.
  def cast_vote!(card)
    update!(vote: vote == card ? nil : card)
  end

  def toggle_spectator!
    update!(spectator: !spectator?, vote: nil)
  end

  private
    def vote_is_on_the_deck
      errors.add(:vote, "is not on this deck") if vote.present? && !room.card_deck.include?(vote)
    end
end
