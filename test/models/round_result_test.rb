require "test_helper"

class RoundResultTest < ActiveSupport::TestCase
  FIB = Deck.find("fibonacci")
  TSHIRT = Deck.find("tshirt")

  test "average ignores special cards and suggests the nearest card" do
    result = RoundResult.new(%w[3 5 5 ? ☕], FIB)
    assert_equal 4.3, result.average
    assert_equal "5", result.suggestion
    assert_not result.consensus?
  end

  test "half point counts as 0.5" do
    assert_equal 0.8, RoundResult.new(%w[½ 1], FIB).average
  end

  test "ties between cards round up" do
    assert_equal "3", RoundResult.new(%w[2 3], FIB).suggestion # avg 2.5
  end

  test "consensus requires every vote to be the same estimate" do
    assert RoundResult.new(%w[8 8 8], FIB).consensus?
    assert_not RoundResult.new(%w[8 8 ?], FIB).consensus?
    assert_not RoundResult.new(%w[? ?], FIB).consensus?
  end

  test "non-numeric deck suggests the most common card, ties go bigger" do
    result = RoundResult.new(%w[S M M L L], TSHIRT)
    assert_nil result.average
    assert_equal "L", result.suggestion
  end

  test "distribution follows deck order and nil votes are ignored" do
    result = RoundResult.new([ "8", nil, "2", "8" ], FIB)
    assert_equal({ "2" => 1, "8" => 2 }, result.distribution)
    assert_equal [ "2", "8" ], [ result.min, result.max ]
  end

  test "outliers are the extremes when they're more than one card apart" do
    assert_equal %w[2 13], RoundResult.new(%w[2 5 13], FIB).outliers
    assert_empty RoundResult.new(%w[3 5], FIB).outliers
    assert_empty RoundResult.new(%w[5 5], FIB).outliers
  end

  test "only special cards gives no suggestion" do
    assert_nil RoundResult.new(%w[? ☕], FIB).suggestion
  end
end
