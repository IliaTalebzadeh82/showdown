# The card decks a room can play with. Plain data, no table.
class Deck
  # Cards that mean "no estimate": they're shown but never averaged.
  SPECIAL_CARDS = %w[? ☕].freeze

  DEFINITIONS = {
    "fibonacci" => { name: "Fibonacci", cards: %w[0 ½ 1 2 3 5 8 13 20 40 100 ? ☕] },
    "tshirt"    => { name: "T-shirt",   cards: %w[XS S M L XL XXL ? ☕] },
    "powers"    => { name: "Powers of 2", cards: %w[0 1 2 4 8 16 32 64 ? ☕] }
  }.freeze

  attr_reader :key, :name, :cards

  def self.all = DEFINITIONS.keys.map { find(it) }
  def self.keys = DEFINITIONS.keys
  def self.find(key) = new(key, **DEFINITIONS.fetch(key))

  def initialize(key, name:, cards:)
    @key, @name, @cards = key, name, cards
  end

  def include?(card) = cards.include?(card)

  # Cards that carry an estimate, in deck order.
  def estimate_cards = cards - SPECIAL_CARDS

  # A deck is numeric when every estimate card is a number (so we can average).
  def numeric? = estimate_cards.all? { self.class.to_number(it) }

  def self.special?(card) = SPECIAL_CARDS.include?(card)

  def self.to_number(card)
    return 0.5 if card == "½"
    Float(card, exception: false)
  end
end
