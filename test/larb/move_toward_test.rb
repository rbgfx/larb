# frozen_string_literal: true

require_relative "../test_helper"

class MoveTowardTest < Test::Unit::TestCase
  def test_move_toward_stops_exactly_at_the_target
    [Larb::Vec2.new(3, 4), Larb::Vec3.new(0, 3, 4)].each do |target|
      start = target.class.zero
      assert_equal target * 0.5, start.move_toward(target, 2.5)
      assert_equal start, start.move_toward(target, 0)

      assert_equal target * 1.5, (target * 2).move_toward(target, 2.5)

      point = start
      steps = 0
      (point = point.move_toward(target, 0.3); steps += 1) until point == target
      assert_equal 17, steps
      assert_equal target, target.move_toward(target, 0.3)
      assert_not_same target, start.move_toward(target, 9)
      [-1, Float::NAN].each { |distance| assert_raise(ArgumentError) { start.move_toward(target, distance) } }
    end
  end

  def test_move_toward_reaches_the_target_without_rounding
    from, to = Larb::Vec2.new(0.2, 0), Larb::Vec2.new(0.9, 0)

    assert_equal to, from.move_toward(to, from.distance(to))
  end

  def test_rotate_toward_turns_the_short_way_by_at_most_an_angle
    from, to = [0.2, 1.2].map { |angle| Larb::Quat.from_axis_angle(Larb::Vec3.up, angle) }
    expected = Larb::Quat.from_axis_angle(Larb::Vec3.up, 0.5)

    assert from.rotate_toward(to, 0.3).near?(expected)
    turned = from.rotate_toward(-to, 0.3)
    assert (turned * Larb::Vec3.right).near?(expected * Larb::Vec3.right)
    assert_equal to, from.rotate_toward(to, 1.1)
    assert from.rotate_toward(to, 0).near?(from)
    assert from.rotate_toward(from, 0).near?(from)
    assert_equal Larb::Quat.identity, Larb::Quat.identity.rotate_toward(Larb::Quat.identity, 0)
    far = Larb::Quat.from_axis_angle(Larb::Vec3.up, 2.7)
    assert from.rotate_toward(far, 0.3).near?(expected)
    [-1, Float::INFINITY].each { |angle| assert_raise(ArgumentError) { from.rotate_toward(to, angle) } }
  end
end
