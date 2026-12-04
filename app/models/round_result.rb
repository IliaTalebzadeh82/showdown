# Summary of a revealed round: distribution, average, suggestion, consensus.
class RoundResult
  attr_reader :votes, :deck

  def initialize(votes, deck)
    @votes = votes.compact
    @deck = deck
  end

  def any? = votes.any?

  # Only cards that are an actual estimate (no "?" / "☕").
  def estimates = votes.reject { Deck.special?(it) }

  # { "3" => 2, "5" => 1, "?" => 1 } in deck order.
  def distribution
    tally = votes.tally
    deck.cards.filter_map { [ it, tally[it] ] if tally[it] }.to_h
  end

  def max_count = distribution.values.max || 0

  # Everybody who voted picked the same estimate card.
  def consensus? = estimates.any? && estimates.size == votes.size && estimates.uniq.size == 1

  def average
    return unless deck.numeric? && estimates.any?
    (estimates.sum { Deck.to_number(it) } / estimates.size).round(1)
  end

  # The lowest and highest cards, when they're far enough apart to discuss
  # (more than one step apart on the deck).
  def outliers
    return [] if min.nil? || deck.cards.index(max) - deck.cards.index(min) < 2
    [ min, max ]
  end

  def min = estimates.min_by { deck.cards.index(it) }
  def max = estimates.max_by { deck.cards.index(it) }

  # The card we'd suggest writing down:
  # numeric decks -> deck card closest to the average (ties go up, to be safe);
  # other decks   -> the most common estimate (ties go to the bigger card).
  def suggestion
    return if estimates.empty?

    if (avg = average)
      deck.estimate_cards.min_by { [ (Deck.to_number(it) - avg).abs, -Deck.to_number(it) ] }
    else
      estimates.tally.max_by { |card, count| [ count, deck.cards.index(card) ] }.first
    end
  end
end
