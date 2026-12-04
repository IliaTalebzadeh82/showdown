require "test_helper"

class TeamStatsTest < ActiveSupport::TestCase
  setup do
    room = Room.create!(name: "Sprint")
    3.times do |i|
      room.estimates.create!(story: "S#{i}", points: "5", deck: "fibonacci", rounds: i + 1, consensus: i.zero?,
                             votes: { "Ann" => "5", "Ben" => "13", "Cid" => i.zero? ? "☕" : "3" })
    end
    @stats = TeamStats.new(room.estimates)
  end

  test "summary numbers" do
    assert_equal 3, @stats.stories
    assert_equal "33%", @stats.first_round_rate
    assert_equal "33%", @stats.consensus_rate
    assert_equal 2.0, @stats.average_rounds
    assert_equal "5", @stats.favourite_card
  end

  test "badges" do
    badges = @stats.badges.to_h { [ it.title, it.name ] }
    assert_equal "Ann", badges["The Oracle"]
    assert_equal "Ben", badges["The Pessimist"]
    assert_equal "Cid", badges["Coffee Addict"]
    assert_equal "S2", badges["Toughest story"]
    assert_nil badges["The Optimist"], "Cid only has 2 real votes, below the minimum"
  end
end
