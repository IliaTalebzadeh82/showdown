# Fun stats across every recorded estimate, matched by participant name.
class TeamStats
  MIN_VOTES = 3 # don't crown an Oracle after a single story

  Player = Struct.new(:name, :votes, :hits, :offsets, :coffees, :questions) do
    def hit_rate = votes.zero? ? 0 : hits.fdiv(votes)
    # Average cards above (+) or below (-) the final estimate.
    def bias = offsets.empty? ? 0 : offsets.sum.fdiv(offsets.size)
  end

  Badge = Data.define(:emoji, :title, :name, :detail)

  attr_reader :estimates

  def initialize(estimates)
    @estimates = estimates.to_a
  end

  def any? = estimates.any?

  def players
    @players ||= begin
      players = Hash.new { |h, name| h[name] = Player.new(name, 0, 0, [], 0, 0) }

      estimates.each do |estimate|
        cards = estimate.card_deck.cards
        estimate.votes.each do |name, vote|
          player = players[name]
          player.coffees += 1 if vote == "☕"
          player.questions += 1 if vote == "?"
          next if Deck.special?(vote)

          player.votes += 1
          player.hits += 1 if vote == estimate.points
          player.offsets << cards.index(vote) - cards.index(estimate.points) if cards.index(vote) && cards.index(estimate.points)
        end
      end

      players.values.sort_by { [ -it.hit_rate, it.name ] }
    end
  end

  def badges
    regulars = players.select { it.votes >= MIN_VOTES }
    [
      pick(regulars.max_by(&:hit_rate)) { Badge.new("🔮", "The Oracle", it.name, "#{pct(it.hit_rate)} of votes matched the final estimate") },
      pick(regulars.select { it.bias > 0.25 }.max_by(&:bias)) { Badge.new("🌧️", "The Pessimist", it.name, "votes #{it.bias.round(1)} cards above the final, on average") },
      pick(regulars.select { it.bias < -0.25 }.min_by(&:bias)) { Badge.new("☀️", "The Optimist", it.name, "votes #{it.bias.abs.round(1)} cards below the final, on average") },
      pick(players.select { it.coffees.positive? }.max_by(&:coffees)) { Badge.new("☕", "Coffee Addict", it.name, "played ☕ #{it.coffees}×") },
      pick(players.select { it.questions.positive? }.max_by(&:questions)) { Badge.new("❓", "The Skeptic", it.name, "played ? #{it.questions}×") },
      pick(estimates.select { it.rounds > 1 }.max_by(&:rounds)) { Badge.new("🥊", "Toughest story", it.story.presence || "Untitled", "took #{it.rounds} rounds to settle") }
    ].compact
  end

  def stories = estimates.size
  def first_round_rate = pct(estimates.count { it.rounds == 1 }.fdiv(stories))
  def consensus_rate = pct(estimates.count(&:consensus).fdiv(stories))
  def average_rounds = (estimates.sum(&:rounds).fdiv(stories)).round(1)

  def favourite_card
    estimates.flat_map { it.votes.values }.reject { Deck.special?(it) }.tally.max_by(&:last)&.first
  end

  def pct(ratio) = "#{(ratio * 100).round}%"

  private
    def pick(subject) = subject && yield(subject)
end
