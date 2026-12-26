# frozen_string_literal: true

require_relative "../test_helper"

class ClampTest < Test::Unit::TestCase
  test "clamp keeps each part between numbers or vectors" do
    assert_equal Larb::Vec3[0, 0.5, 1], Larb::Vec3[-2, 0.5, 3].clamp(0, 1)
    assert_equal Larb::Vec2[10, 40], Larb::Vec2[-5, 90].clamp(Larb::Vec2[10, 20], Larb::Vec2[30, 40])
    assert_equal Larb::Vec2[3, 5], Larb::Vec2[3, 9].clamp(0, Larb::Vec2[4, 5])
    assert_equal Larb::Vec2[2, 2], Larb::Vec2[1, 9].clamp(2, 2)
  end

  test "clamp rejects limits in the wrong order and other objects" do
    assert_raise(ArgumentError) { Larb::Vec3.zero.clamp(1, 0) }
    assert_raise(ArgumentError) { Larb::Vec2.zero.clamp(Larb::Vec2[0, 5], Larb::Vec2[9, 4]) }
    assert_raise(TypeError) { Larb::Vec2.zero.clamp(nil, 1) }
  end
end
