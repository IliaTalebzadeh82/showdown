class Room < ApplicationRecord
  has_many :participants, -> { order(:created_at) }, dependent: :delete_all

  # Every change re-renders the room for everyone looking at it (Turbo morph refresh).
  broadcasts_refreshes

  validates :name, presence: true, length: { maximum: 60 }
  validates :deck, inclusion: { in: Deck.keys }
  validates :slug, presence: true, uniqueness: true

  before_validation :assign_slug, on: :create

  def to_param = slug

  def card_deck = Deck.find(deck)

  def voters = participants.reject(&:spectator?)
  def spectators = participants.select(&:spectator?)
  def voted_count = voters.count(&:voted?)
  def everyone_voted? = voters.any? && voters.all?(&:voted?)

  def result = RoundResult.new(voters.map(&:vote), card_deck)

  def reveal!
    update!(revealed: true) unless revealed?
  end

  # Clears every vote and starts the next round (same deck).
  def new_round!
    transaction do
      participants.update_all(vote: nil, updated_at: Time.current)
      update!(revealed: false, round: round + 1)
    end
  end

  # Switching decks invalidates current votes, so it also starts a new round.
  def change_deck!(new_deck)
    return true if new_deck == deck
    transaction do
      participants.update_all(vote: nil, updated_at: Time.current)
      update!(deck: new_deck, revealed: false, round: round + 1)
    end
  end

  private
    def assign_slug
      self.slug ||= loop do
        candidate = SecureRandom.alphanumeric(8).downcase
        break candidate unless Room.exists?(slug: candidate)
      end
    end
end
