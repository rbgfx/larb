# frozen_string_literal: true

require_relative "../test_helper"

class PatternMatchingTest < Test::Unit::TestCase
  test "values match arrays and hashes of their parts" do
    Larb::Vec2[1, 2] => [x, y]
    assert_equal [1.0, 2.0], [x, y]
    Larb::Vec3[1, 2, 3] => { x:, z: }
    assert_equal [1.0, 3.0], [x, z]
    Larb::Vec4[1, 2, 3, 4] => [*, w]
    assert_equal 4.0, w
    Larb::Color[0.5, 0, 0, 1] => { r:, a: }
    assert_equal [0.5, 1.0], [r, a]
    Larb::Quat.identity => { w: }
    assert_equal 1.0, w
    assert_false((Larb::Vec2[1, 2] in [_, _, _]))
    assert_false((Larb::Vec2[1, 2] in { z: }))
  end
end
