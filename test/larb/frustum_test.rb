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

  def test_agrees_with_the_six_planes_of_a_turned_camera
    view = Larb::Mat4.look_at(V[3, 4, 5], V[1, -2, 0], V.up)
    frustum = Larb::Frustum.new(Larb::Mat4.perspective(Math::PI / 2, 1, 1, 10) * view)
    # Signed distances to the planes of a camera that sees 45 degrees to each side, from 1 to 10 in front of it.
    distances = lambda do |point|
      x, y, z = view.transform_point(point).to_a
      [-z - 1, z + 10, *[x, -x, y, -y].map { |side| (side - z) / Math.sqrt(2) }]
    end
    random = Random.new(3)
    results = Array.new(300) do
      low = V[*Array.new(3) { random.rand(-12.0..12.0) }]
      size = Array.new(3) { random.rand(0.0..4.0) }
      corners = [0, size[0]].product([0, size[1]], [0, size[2]]).map { |offset| low + V[*offset] }
      box = corners.map(&distances).transpose.none? { |plane| plane.all?(&:negative?) }
      sphere = distances.call(low).all? { |distance| distance >= -size[0] }

      assert_equal box, frustum.intersects_box?(low, corners.last)
      assert_equal sphere, frustum.intersects_sphere?(low, size[0])
      [box, sphere]
    end
    results.transpose.each { |kind| assert_operator kind.tally.values.min, :>, 30 }
  end

  def test_touching_a_plane_counts_as_inside
    frustum = Larb::Frustum.new(Larb::Mat4.orthographic(-1, 1, -1, 1, 0, 2))

    assert_true frustum.intersects_sphere?(V[3, 0, -1], 2)
    assert_true frustum.intersects_box?(V[1, 0, -1], V[2, 1, 0])
  end

  def test_model_space
    camera = Larb::Mat4.orthographic(-1, 1, -1, 1, 0.1, 10)
    corners = Struct.new(:x, :y, :z).then { |point| [point.new(-1, -1, -1), point.new(1, 1, 1)] }

    assert_true Larb::Frustum.new(camera * Larb::Mat4.translation(1.9, 0, -5)).intersects_box?(*corners)
    assert_false Larb::Frustum.new(camera * Larb::Mat4.translation(2.1, 0, -5)).intersects_box?(*corners)
  end
end
