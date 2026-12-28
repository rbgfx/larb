# frozen_string_literal: true

require_relative "../test_helper"

class PathTest < Test::Unit::TestCase
  V = Larb::Vec3

  def test_passes_through_every_point_at_a_steady_speed
    points = [V[0, 0, 0], V[1, 0, 0], V[9, 4, 0], V[9, 5, 2]]
    path = Larb::Path.new(points)
    places = Array.new(1001) { |step| path.at(path.length * step / 1000) }

    points.each { |point| assert_operator places.map { |place| place.distance(point) }.min, :<, path.length / 1000 }
    assert places.first.near?(points.first)
    assert places.last.near?(points.last)
    steps = places.each_cons(2).map { |from, to| from.distance(to) }
    assert_in_delta path.length / 1000, steps.min, path.length / 40_000
    assert_in_delta path.length / 1000, steps.max, path.length / 40_000
  end

  def test_two_points_make_a_straight_line
    path = Larb::Path.new([Larb::Vec2[1, 1], Larb::Vec2[1, 1], Larb::Vec2[4, 5]])

    assert_in_delta 5, path.length, 1e-9
    assert path.at(2.5).near?(Larb::Vec2[2.5, 3])
    assert path.direction_at(5).near?(Larb::Vec2[0.6, 0.8])
    assert path.direction_at(-3).near?(Larb::Vec2[0.6, 0.8])
    assert path.at(-3).near?(Larb::Vec2[1, 1])
    assert path.at(99).near?(Larb::Vec2[4, 5])
  end

  def test_a_closed_path_goes_around
    corners = [V[1, 0, 0], V[0, 0, 1], V[-1, 0, 0], V[0, 0, -1]]
    path = Larb::Path.new(corners, closed: true)

    corners.each_with_index { |corner, index| assert path.at(path.length * index / 4).near?(corner, 1e-3) }
    assert path.at(path.length * 1.25).near?(path.at(path.length * 0.25), 1e-9)
    assert path.at(-path.length / 4).near?(corners.last, 1e-3)
    assert_in_delta path.length, Larb::Path.new([*corners, corners.first], closed: true).length, 1e-9
    # The path turns smoothly where it closes.
    assert path.direction_at(path.length - 1e-3).near?(path.direction_at(1e-3), 0.01)
    assert path.direction_at(0).near?(V[0, 0, 1], 0.01)
  end

  def test_a_path_may_turn_back
    path = Larb::Path.new([V[0, 0, 0], V[1, 0, 0], V[0, 0, 0]])

    assert_in_delta 2, path.length, 1e-3
    assert path.direction_at(0.5).near?(V[1, 0, 0], 1e-6)
    assert path.direction_at(1.5).near?(V[-1, 0, 0], 1e-6)
  end

  def test_needs_two_different_points
    [[], [V.zero], [V.zero, V.zero]].each do |points|
      assert_raise(ArgumentError) { Larb::Path.new(points) }
      assert_raise(ArgumentError) { Larb::Path.new(points, closed: true) }
    end
  end
end
