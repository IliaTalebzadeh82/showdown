# One story's final estimate, recorded when the team moves to the next story.
class Estimate < ApplicationRecord
  belongs_to :room, touch: true

  def card_deck = Deck.find(deck)
end
