class Room < ApplicationRecord
  TIMER_MAX = 10.minutes

  has_many :participants, -> { order(:created_at) }, dependent: :delete_all
  has_many :estimates, -> { order(:created_at) }, dependent: :delete_all
  belongs_to :facilitator, class_name: "Participant", optional: true

  # Every change re-renders the room for everyone looking at it (Turbo morph refresh).
  broadcasts_refreshes

  normalizes :story, with: -> { it.squish.presence }

  validates :name, presence: true, length: { maximum: 60 }
  validates :story, length: { maximum: 120 }
  validates :deck, inclusion: { in: Deck.keys }
  validates :slug, presence: true, uniqueness: true

  before_validation :assign_slug, on: :create

  def to_param = slug

  # Ephemeral events (thrown tomatoes) that aren't worth a page refresh.
  def events_stream = "room:#{id}:events"

  def card_deck = Deck.find(deck)

  def voters = participants.reject(&:spectator?)
  def spectators = participants.select(&:spectator?)

  # Voters we're waiting for: connected ones, plus anyone who already voted.
  def active_voters = voters.select { it.online? || it.voted? }
  def voted_count = voters.count(&:voted?)
  def everyone_voted? = active_voters.any? && active_voters.all?(&:voted?)

  def result = RoundResult.new(voters.map(&:vote), card_deck)

  # --- facilitator lock -------------------------------------------------

  def locked? = facilitator_id.present?
  def controllable_by?(participant) = !locked? || facilitator_id == participant&.id

  # --- round lifecycle --------------------------------------------------

  def reveal!
    update!(revealed: true, timer_ends_at: nil) unless revealed?
  end

  # Same story, everybody votes again.
  def revote!
    clear_votes!(voting_rounds: voting_rounds + 1)
  end

  # Writes the story into the history (unless points is blank = skip) and moves on.
  def next_story!(points)
    transaction do
      record_estimate!(points) if points.present?
      clear_votes!(story: nil, voting_rounds: 1)
    end
  end

  # Switching decks invalidates current votes, so it also starts a new round.
  def change_deck!(new_deck)
    return true if new_deck == deck
    clear_votes!(deck: new_deck, voting_rounds: 1)
  end

  # --- discussion timer -------------------------------------------------

  def timer_remaining = timer_ends_at ? [ (timer_ends_at - Time.current).ceil, 0 ].max : nil
  def timer_running? = timer_remaining.to_i.positive?

  # Starts the timer, or extends it if it's already running.
  def add_time!(seconds)
    from = timer_running? ? timer_ends_at : Time.current
    update!(timer_ends_at: [ from + seconds.to_i.clamp(1, TIMER_MAX), Time.current + TIMER_MAX ].min)
  end

  def stop_timer! = update!(timer_ends_at: nil)

  # --- history ----------------------------------------------------------

  def total_points = estimates.sum { Deck.to_number(it.points) || 0 }.then { it % 1 == 0 ? it.to_i : it }

  def history_markdown
    lines = [ "## #{name} — #{Date.current.to_fs(:long)}", "", "| # | Story | Points | Rounds |", "| --- | --- | --- | --- |" ]
    estimates.each_with_index do |e, i|
      lines << "| #{i + 1} | #{e.story.presence || '—'} | #{e.points} | #{e.rounds} |"
    end
    lines << "" << "**Total: #{total_points} points** (#{estimates.size} stories)" if card_deck.numeric?
    lines.join("\n")
  end

  private
    def clear_votes!(**changes)
      transaction do
        participants.update_all(vote: nil, updated_at: Time.current)
        update!(revealed: false, round: round + 1, timer_ends_at: nil, **changes)
      end
    end

    def record_estimate!(points)
      raise ActiveRecord::RecordInvalid, self unless card_deck.estimate_cards.include?(points)

      estimates.create!(
        story: story, points: points, deck: deck, rounds: voting_rounds,
        consensus: revealed? && result.consensus?,
        votes: voters.select(&:voted?).to_h { [ it.name, it.vote ] }
      )
    end

    def assign_slug
      self.slug ||= loop do
        candidate = SecureRandom.alphanumeric(8).downcase
        break candidate unless Room.exists?(slug: candidate)
      end
    end
end
