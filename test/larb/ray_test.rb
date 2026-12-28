# frozen_string_literal: true

require_relative "../test_helper"

class RayTest < Test::Unit::TestCase
  V = Larb::Vec3

  def ray(origin = V[0, 0, 5], direction = V[0, 0, -2]) = Larb::Ray.new(origin, direction)

  def test_direction_has_unit_length_and_copies_its_arguments
    origin = V[0, 0, 5]
    ray = ray(origin)
    origin.x = 9

    assert_equal [V[0, 0, 5], V[0, 0, -1]], [ray.origin, ray.direction]
    assert_equal V[0, 0, 2], ray.at(3)
    assert_equal "Ray[Vec3[0.0, 0.0, 5.0], Vec3[0.0, 0.0, -1.0]]", ray.inspect
    assert_raise(ArgumentError) { ray(origin, V.zero) }
  end

  def test_plane
    assert_equal 5, ray.distance_to_plane(V[3, 3, 0], V[0, 0, 7])
    assert_in_delta Math.sqrt(50), ray(V[0, 5, 0], V[1, -1, 0]).distance_to_plane(V.zero, V.up), 1e-12
    assert_nil ray.distance_to_plane(V[0, 0, 6], V[0, 0, 1])
    assert_equal 0.5, ray.distance_to_plane(V[0, 0, 4.5], V[0, 0, 1])
    assert_equal 0, ray.distance_to_plane(V[1, 1, 5], V[0, 0, 1])
    [-1, 0, 1].each { |height| assert_nil ray.distance_to_plane(V[0, height, 0], V.up) }
  end

  def test_sphere
    assert_equal 4, ray.distance_to_sphere(V.zero, 1)
    assert_equal 5, ray.distance_to_sphere(V[1, 0, 0], 1)
    assert_equal 1, ray.distance_to_sphere(V[0, 0, 5], 1)
    # The ray passes 3 from the center, so it meets the sphere 4 before and 4 behind that.
    assert_in_delta 6, ray.distance_to_sphere(V[3, 0, -5], 5), 1e-12
    assert_equal 0.5, ray.distance_to_sphere(V[0, 0, 3.5], 1)
    assert_equal 0, ray.distance_to_sphere(V[0, 0, 4], 1)
    assert_nil ray.distance_to_sphere(V[1.01, 0, 0], 1)
    assert_nil ray.distance_to_sphere(V[0, 0, 9], 1)
  end

  def test_box
    assert_equal 4, ray.distance_to_box(V[-1, -1, -1], V[1, 1, 1])
    assert_equal 4, ray.distance_to_box(V[0, 0, -1], V[1, 1, 1])
    assert_equal 1, ray.distance_to_box(V[-1, -1, 4], V[1, 1, 6])
    assert_in_delta Math.sqrt(3), ray(V[2, 2, 2], V[-1, -1, -1]).distance_to_box(V[-1, -1, -1], V[1, 1, 1]), 1e-12
    # From above and beside the box, along (0.6, -0.8, 0) to its left side at (-1, 0, 0).
    assert_in_delta 5, ray(V[-4, 4, 0], V[3, -4, 0]).distance_to_box(V[-1, -1, -1], V[1, 1, 1]), 1e-12
    assert_equal 4, ray.distance_to_box(V[-1, -1, -1], V[0, 0, 1])
    assert_in_delta Math.sqrt(2), ray(V[0, 2, 0], V[1, -1, 0]).distance_to_box(V[-1, -1, -1], V[1, 1, 1]), 1e-12
    assert_nil ray.distance_to_box(V[1, 1, -1], V[2, 2, 1])
    assert_nil ray.distance_to_box(V[-1, -1, 6], V[1, 1, 7])
    assert_nil ray(V[0, 3, 0], V[1, -1, 0]).distance_to_box(V[-1, -1, -1], V[1, 1, 1])
  end

  def test_triangle
    corners = [V[-1, -1, 0], V[1, -1, 0], V[0, 1, 0]]

    assert_equal 5, ray.distance_to_triangle(*corners)
    assert_equal 5, ray.distance_to_triangle(*corners.reverse)
    assert_equal 5, ray(V[0.5, 0, 5]).distance_to_triangle(*corners)
    assert_equal [0.5, 0], [0.5, 0].map { |height| ray(V[0, 0, height]).distance_to_triangle(*corners) }
    assert_nil ray(V[0, 0, -0.5]).distance_to_triangle(*corners)
    assert_nil ray(V[-1, 0, 5]).distance_to_triangle(*corners)
    assert_nil ray(V[1, 1, 5]).distance_to_triangle(*corners)
    assert_nil ray(V[0, -1.5, 5]).distance_to_triangle(*corners)
    assert_nil ray(V[0, 0, -5]).distance_to_triangle(*corners)
    assert_nil ray(V[0, 0, 5], V[1, 0, 0]).distance_to_triangle(*corners)
    assert_nil ray.distance_to_triangle(V.zero, V.zero, V.zero)
  end

  def test_accepts_points_of_other_libraries
    point = Struct.new(:x, :y, :z)
    ray = Larb::Ray.new(point.new(0, 0, 5), point.new(0, 0, -1))
    low, high = point.new(-1, -1, -1), point.new(1, 1, 1)

    assert_equal 4, ray.distance_to_box(low, high)
    assert_equal 4, ray.distance_to_sphere(point.new(0, 0, 0), 1)
    assert_equal 4, ray.distance_to_plane(high, point.new(0, 0, 1))
    assert_equal 4, ray.distance_to_triangle(point.new(-1, -1, 1), point.new(1, -1, 1), high)
  end

  def test_through_follows_the_pixels_of_a_camera
    camera = Larb::Mat4.perspective(Math::PI / 2, 2, 0.1, 100) * Larb::Mat4.look_at(V[0, 0, 5], V.zero, V.up)
    middle = Larb::Ray.through(200, 100, 400, 200, camera)
    corner = Larb::Ray.through(0, 0, 400, 200, camera)

    assert middle.origin.near?(V[0, 0, 4.9])
    assert middle.direction.near?(V[0, 0, -1])
    assert corner.direction.near?(V[-2, 1, -1].normalize)
  end

  def test_project_returns_the_pixel_of_a_point
    camera = Larb::Mat4.perspective(Math::PI / 2, 2, 1, 100) * Larb::Mat4.look_at(V[0, 0, 5], V.zero, V.up)

    assert camera.project(V[0, 0, 4], 400, 200).near?(V[200, 100, 0])
    assert_in_delta 1, camera.project(V[0, 0, -95], 400, 200).z, 1e-9
    assert camera.project(V[-10, 5, 0], 400, 200).near?(V[0, 0, 80.0 / 99])
    assert_equal [true, 450.0], camera.project(V[12.5, 0, 0], 400, 200).then { |pixel| [pixel.x > 400, pixel.x.round(6)] }
    assert_nil camera.project(V[0, 0, 5], 400, 200)
    assert_nil camera.project(V[0, 0, 6], 400, 200)

    [[17, 180], [399, 3]].each do |x, y|
      pixel = camera.project(Larb::Ray.through(x, y, 400, 200, camera).at(7), 400, 200)
      assert_in_delta x, pixel.x, 1e-6
      assert_in_delta y, pixel.y, 1e-6
    end
  end

  def test_explains_arguments_that_are_no_vectors
    ray = Larb::Ray.new(V.zero, V.up)
    [-> { Larb::Ray.new([0, 0, 0], V.up) }, -> { ray.distance_to_sphere([0, 0, 0], 1) }, -> { ray.distance_to_box([0, 0, 0], V.up) }].each do |wrong|
      assert_equal "expected a Larb::Vec3, got [0, 0, 0]", assert_raise(TypeError, &wrong).message
    end
  end
end
