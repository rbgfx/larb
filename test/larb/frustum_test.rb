# frozen_string_literal: true

require_relative "../test_helper"

class FrustumTest < Test::Unit::TestCase
  V = Larb::Vec3

  def setup
    projection = Larb::Mat4.perspective(Math::PI / 2, 1, 1, 10)
    @frustum = Larb::Frustum.new(projection * Larb::Mat4.look_at(V[0, 0, 5], V.zero, V.up))
  end

  def test_sphere
    assert_true @frustum.intersects_sphere?(V.zero, 1)
    assert_true @frustum.intersects_sphere?(V[6, 0, 0], 1)
    assert_false @frustum.intersects_sphere?(V[7, 0, 0], 1)
    assert_false @frustum.intersects_sphere?(V[0, -7, 0], 1)
    assert_true @frustum.intersects_sphere?(V[0, 0, 4.5], 1)
    assert_false @frustum.intersects_sphere?(V[0, 0, 5.5], 1)
    assert_true @frustum.intersects_sphere?(V[0, 0, -5.5], 1)
    assert_false @frustum.intersects_sphere?(V[0, 0, -6.5], 1)
  end

  def test_box
    assert_true @frustum.intersects_box?(V[-1, -1, -1], V[1, 1, 1])
    assert_true @frustum.intersects_box?(V[-100, -100, -100], V[100, 100, 100])
    assert_true @frustum.intersects_box?(V[4.9, -1, 0], V[6, 1, 0])
    assert_false @frustum.intersects_box?(V[5.1, -1, 0], V[6, 1, 0])
    assert_false @frustum.intersects_box?(V[-1, -1, 4.1], V[1, 1, 6])
  end

  def test_model_space
    camera = Larb::Mat4.orthographic(-1, 1, -1, 1, 0.1, 10)
    corners = Struct.new(:x, :y, :z).then { |point| [point.new(-1, -1, -1), point.new(1, 1, 1)] }

    assert_true Larb::Frustum.new(camera * Larb::Mat4.translation(1.9, 0, -5)).intersects_box?(*corners)
    assert_false Larb::Frustum.new(camera * Larb::Mat4.translation(2.1, 0, -5)).intersects_box?(*corners)
  end
end
