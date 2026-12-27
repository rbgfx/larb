# frozen_string_literal: true

require_relative "../test_helper"

class Mat4Test < Test::Unit::TestCase
  def test_new_identity_by_default
    m = Larb::Mat4.new
    assert_equal 1.0, m[0]
    assert_equal 1.0, m[5]
    assert_equal 1.0, m[10]
    assert_equal 1.0, m[15]
    assert_equal 0.0, m[1]
    assert_equal 0.0, m[4]
  end

  def test_new_with_data
    data = Array.new(16) { |i| i.to_f }
    m = Larb::Mat4.new(data)
    assert_equal data, m.data
  end

  def test_identity
    m = Larb::Mat4.identity
    assert_equal 1.0, m[0]
    assert_equal 1.0, m[5]
    assert_equal 1.0, m[10]
    assert_equal 1.0, m[15]
  end

  def test_zero
    m = Larb::Mat4.zero
    16.times { |i| assert_equal 0.0, m[i] }
  end

  def test_translation
    m = Larb::Mat4.translation(1, 2, 3)
    assert_equal 1.0, m[12]
    assert_equal 2.0, m[13]
    assert_equal 3.0, m[14]
    assert_equal 1.0, m[0]
    assert_equal 1.0, m[5]
    assert_equal 1.0, m[10]
    assert_equal 1.0, m[15]
  end

  def test_scaling
    m = Larb::Mat4.scaling(2, 3, 4)
    assert_equal 2.0, m[0]
    assert_equal 3.0, m[5]
    assert_equal 4.0, m[10]
    assert_equal 1.0, m[15]
  end

  def test_rotation_x
    m = Larb::Mat4.rotation_x(Math::PI / 2)
    assert_equal 1.0, m[0]
    assert_in_delta 0.0, m[5], 1e-10
    assert_in_delta 1.0, m[6], 1e-10
    assert_in_delta(-1.0, m[9], 1e-10)
    assert_in_delta 0.0, m[10], 1e-10
  end

  def test_rotation_y
    m = Larb::Mat4.rotation_y(Math::PI / 2)
    assert_in_delta 0.0, m[0], 1e-10
    assert_in_delta(-1.0, m[2], 1e-10)
    assert_equal 1.0, m[5]
    assert_in_delta 1.0, m[8], 1e-10
    assert_in_delta 0.0, m[10], 1e-10
  end

  def test_rotation_z
    m = Larb::Mat4.rotation_z(Math::PI / 2)
    assert_in_delta 0.0, m[0], 1e-10
    assert_in_delta 1.0, m[1], 1e-10
    assert_in_delta(-1.0, m[4], 1e-10)
    assert_in_delta 0.0, m[5], 1e-10
    assert_equal 1.0, m[10]
  end

  def test_rotation
    m = Larb::Mat4.rotation(Larb::Vec3.new(0, 1, 0), Math::PI / 2)
    assert_in_delta 0.0, m[0], 1e-10
    assert_in_delta 1.0, m[8], 1e-10
  end

  def test_look_at
    eye = Larb::Vec3.new(0, 0, 5)
    target = Larb::Vec3.new(0, 0, 0)
    up = Larb::Vec3.new(0, 1, 0)
    m = Larb::Mat4.look_at(eye, target, up)
    assert_instance_of Larb::Mat4, m
    assert_in_delta(-5.0, m[14], 1e-10)
  end

  def test_perspective_explains_degrees_and_distances
    [60, 0, -1, Math::PI, Float::NAN].each do |fov|
      assert_match(/in radians.*got #{fov}/, assert_raise(ArgumentError) { Larb::Mat4.perspective(fov, 1, 0.1, 100) }.message)
    end
    [[0, 100], [-1, 100], [1, 1], [1, Float::INFINITY]].each do |near, far|
      error = assert_raise(ArgumentError) { Larb::Mat4.perspective(1, 1, near, far) }
      assert_equal "near and far must be two different distances above 0, got #{near} and #{far}", error.message
    end
    assert_raise(ArgumentError) { Larb::Mat4.perspective(1, 0, 0.1, 100) }
    assert_equal(-1.0, Larb::Mat4.perspective(1, 1, 100, 0.1)[11])
  end

  def test_projections_explain_empty_ranges
    projections = [:orthographic, :frustum]
    projections.each do |name|
      { "left and right" => [1, 1, 0, 1, 1, 2], "bottom and top" => [0, 1, 1, 1, 1, 2], "near and far" => [0, 1, 0, 1, 1, 1] }.each do |names, range|
        error = assert_raise(ArgumentError) { Larb::Mat4.public_send(name, *range) }
        assert_equal "#{names} must be finite and different, got 1 and 1", error.message
      end
    end
    assert_equal(-1.0, Larb::Mat4.orthographic(0, 800, 600, 0, 0, 2)[14])
  end

  def test_look_at_explains_wrong_arguments
    origin, up = Larb::Vec3.zero, Larb::Vec3.up
    {
      [[0, 0, 5], origin, up] => "expected a Larb::Vec3, got [0, 0, 5]",
      [up, up, up] => "eye and target must differ",
      [up, origin, up] => "up must not be parallel to the view direction"
    }.each do |arguments, message|
      assert_equal message, assert_raise(ArgumentError, TypeError) { Larb::Mat4.look_at(*arguments) }.message
    end
    assert_raise(TypeError) { Larb::Mat4.identity.transform_point([1, 2, 3]) }
  end

  def test_rotation_explains_an_axis_that_is_no_vector
    [-> { Larb::Mat4.rotation([0, 1, 0], 1) }, -> { Larb::Quat.from_axis_angle([0, 1, 0], 1) }].each do |rotation|
      assert_equal "axis must be a Larb::Vec3, got [0, 1, 0]", assert_raise(TypeError, &rotation).message
    end
  end

  def test_perspective
    m = Larb::Mat4.perspective(Math::PI / 4, 16.0 / 9.0, 0.1, 100.0)
    assert_instance_of Larb::Mat4, m
    assert_equal(-1.0, m[11])
  end

  def test_orthographic
    m = Larb::Mat4.orthographic(-1, 1, -1, 1, 0.1, 100)
    assert_instance_of Larb::Mat4, m
    assert_equal 1.0, m[0]
    assert_equal 1.0, m[5]
  end

  def test_index_access
    m = Larb::Mat4.identity
    assert_equal 1.0, m[0]
    assert_equal 0.0, m[1]
  end

  def test_index_assignment
    m = Larb::Mat4.identity
    m[0] = 5.0
    assert_equal 5.0, m[0]
  end

  def test_multiply_mat4
    m1 = Larb::Mat4.translation(1, 0, 0)
    m2 = Larb::Mat4.translation(0, 1, 0)
    result = m1 * m2
    assert_equal 1.0, result[12]
    assert_equal 1.0, result[13]
  end

  def test_multiply_identity
    m = Larb::Mat4.translation(1, 2, 3)
    result = Larb::Mat4.identity * m
    assert_equal m.data, result.data
  end

  def test_multiply_vec4
    m = Larb::Mat4.translation(1, 2, 3)
    v = Larb::Vec4.new(0, 0, 0, 1)
    result = m * v
    assert_equal 1.0, result.x
    assert_equal 2.0, result.y
    assert_equal 3.0, result.z
    assert_equal 1.0, result.w
  end

  def test_multiply_vec3
    m = Larb::Mat4.translation(1, 2, 3)
    v = Larb::Vec3.new(0, 0, 0)
    result = m * v
    assert_equal 1.0, result.x
    assert_equal 2.0, result.y
    assert_equal 3.0, result.z
  end

  def test_transpose
    data = Array.new(16) { |i| i.to_f }
    m = Larb::Mat4.new(data)
    result = m.transpose
    assert_equal 4.0, result[1]
    assert_equal 1.0, result[4]
    assert_equal 8.0, result[2]
    assert_equal 2.0, result[8]
  end

  def test_inverse
    m = Larb::Mat4.translation(1, 2, 3)
    inv = m.inverse
    result = m * inv
    assert_in_delta 1.0, result[0], 1e-10
    assert_in_delta 1.0, result[5], 1e-10
    assert_in_delta 1.0, result[10], 1e-10
    assert_in_delta 1.0, result[15], 1e-10
    assert_in_delta 0.0, result[12], 1e-10
    assert_in_delta 0.0, result[13], 1e-10
    assert_in_delta 0.0, result[14], 1e-10
  end

  def test_inverse_singular
    m = Larb::Mat4.zero
    assert_raise_message("Matrix is not invertible") { m.inverse }
  end

  def test_to_a
    m = Larb::Mat4.identity
    arr = m.to_a
    assert_equal m.data, arr
    arr[0] = 999
    assert_equal 1.0, m.data[0]
  end

  def test_determinant
    m = Larb::Mat4.identity
    assert_equal 1.0, m.determinant
  end

  def test_determinant_zero
    m = Larb::Mat4.zero
    assert_equal 0.0, m.determinant
  end

  def test_determinant_scaling
    m = Larb::Mat4.scaling(2, 3, 4)
    assert_equal 24.0, m.determinant
  end

  def test_add
    m1 = Larb::Mat4.identity
    m2 = Larb::Mat4.identity
    result = m1 + m2
    assert_equal 2.0, result[0]
    assert_equal 2.0, result[5]
  end

  def test_subtract
    m1 = Larb::Mat4.identity
    m2 = Larb::Mat4.identity
    result = m1 - m2
    assert_equal 0.0, result[0]
    assert_equal 0.0, result[5]
  end

  def test_equality
    m1 = Larb::Mat4.identity
    m2 = Larb::Mat4.identity
    assert_equal m1, m2
  end

  def test_inequality
    m1 = Larb::Mat4.identity
    m2 = Larb::Mat4.translation(1, 0, 0)
    assert_not_equal m1, m2
  end

  def test_near
    m1 = Larb::Mat4.identity
    m2 = Larb::Mat4.identity
    m2[0] = 1.0000001
    assert m1.near?(m2)
  end

  def test_extract_translation
    m = Larb::Mat4.translation(1, 2, 3)
    result = m.extract_translation
    assert_equal Larb::Vec3.new(1, 2, 3), result
  end

  def test_extract_scale
    m = Larb::Mat4.scaling(2, 3, 4)
    result = m.extract_scale
    assert_in_delta 2.0, result.x, 1e-10
    assert_in_delta 3.0, result.y, 1e-10
    assert_in_delta 4.0, result.z, 1e-10
  end

  def test_frustum
    m = Larb::Mat4.frustum(-1, 1, -1, 1, 0.1, 100)
    assert_instance_of Larb::Mat4, m
  end

  def test_from_quaternion
    q = Larb::Quat.from_axis_angle(Larb::Vec3.new(0, 1, 0), Math::PI / 2)
    m = Larb::Mat4.from_quaternion(q)
    assert_instance_of Larb::Mat4, m
    assert_in_delta 0.0, m[0], 1e-10
  end

  def test_inspect
    m = Larb::Mat4.identity
    assert_match(/Mat4/, m.inspect)
  end

  def test_trs_applies_scale_rotation_then_translation
    matrix = Larb::Mat4.trs(
      Larb::Vec3.new(1, 2, 3),
      Larb::Quat.from_axis_angle(Larb::Vec3.back, Math::PI / 2),
      Larb::Vec3.new(2, 3, 4)
    )
    assert_finite_close [1, 2, 3], matrix.extract_translation.to_a
    assert_finite_close [-2, 4, 7, 1], (matrix * Larb::Vec4.new(1, 1, 1, 1)).to_a
  end

  def test_decomposition_round_trips_signed_scales
    rotations = [Larb::Quat.identity] + [Larb::Vec3.right, Larb::Vec3.up, Larb::Vec3.forward].map do |axis|
      Larb::Quat.from_axis_angle(axis, Math::PI)
    end
    rotations << Larb::Quat.from_axis_angle(Larb::Vec3.new(1, 2, 3), 1.2)
    [-1, 1].repeated_permutation(3) do |signs|
      rotations.each do |rotation|
        scale = Larb::Vec3.new(signs[0] * 2, signs[1] * 3, signs[2] * 4)
        matrix = Larb::Mat4.trs(Larb::Vec3.new(1, 2, 3), rotation, scale)
        extracted_rotation = matrix.extract_rotation
        extracted_scale = matrix.extract_scale
        assert extracted_rotation.to_a.all?(&:finite?)
        assert_in_delta 1.0, extracted_rotation.length, 1e-12
        assert_equal signs.inject(:*) < 0, extracted_scale.x < 0
        rebuilt = Larb::Mat4.trs(matrix.extract_translation, extracted_rotation, extracted_scale)
        assert_finite_close matrix.to_a, rebuilt.to_a
      end
    end
  end

  def test_decomposition_handles_extreme_scales
    [1e-200, 1e200].each do |magnitude|
      matrix = Larb::Mat4.scaling(-magnitude, magnitude, magnitude)
      scale = matrix.extract_scale
      assert_finite_close [-1, 1, 1], scale.to_a.map { |value| value / magnitude }
      assert_finite_close [0, 0, 0, 1], matrix.extract_rotation.to_a
    end
  end

  def test_decomposition_rejects_unsupported_matrices
    shear = Larb::Mat4.identity
    shear[4] = 0.5
    nonfinite = Larb::Mat4.identity
    nonfinite[0] = Float::NAN
    matrices = [shear, nonfinite, Larb::Mat4.scaling(0, 1, 1),
                Larb::Mat4.perspective(Math::PI / 4, 1, 0.1, 100)]
    matrices.each do |matrix|
      assert_raise(ArgumentError) { matrix.extract_rotation }
      assert_raise(ArgumentError) { matrix.extract_scale }
    end
  end

  def test_look_at_rejects_degenerate_directions
    origin = Larb::Vec3.zero
    assert_raise(ArgumentError) { Larb::Mat4.look_at(origin, origin, Larb::Vec3.up) }
    assert_raise(ArgumentError) { Larb::Mat4.look_at(origin, Larb::Vec3.forward, origin) }
    assert_raise(ArgumentError) { Larb::Mat4.look_at(origin, Larb::Vec3.forward, Larb::Vec3.forward) }
    assert_raise(ArgumentError) do
      Larb::Mat4.look_at(origin, Larb::Vec3.new(Float::NAN, 0, 1), Larb::Vec3.up)
    end
  end

  def test_look_at_normalizes_extreme_directions
    [1e-200, 1e200].each do |magnitude|
      matrix = Larb::Mat4.look_at(Larb::Vec3.zero, Larb::Vec3.new(0, 0, -magnitude),
                                 Larb::Vec3.new(0, magnitude, 0))
      assert_finite_close Larb::Mat4.identity.to_a, matrix.to_a
    end
  end

  def test_transform_point_applies_translation_and_projection
    affine = Larb::Mat4.trs(Larb::Vec3.new(1, 2, 3), Larb::Quat.from_axis_angle(Larb::Vec3.up, Math::PI / 2), Larb::Vec3.new(2, 2, 2))
    assert_true affine.transform_point(Larb::Vec3.new(1, 0, 0)).near?(Larb::Vec3.new(1, 2, 1))

    projection = Larb::Mat4.perspective(Math::PI / 2, 1, 1, 10)
    assert_true projection.transform_point(Larb::Vec3.new(1, 1, -2)).near?((projection * Larb::Vec3.new(1, 1, -2)).perspective_divide)
    assert_raise(ArgumentError) { projection.transform_point(Larb::Vec3.zero) }
  end

  def test_transform_direction_ignores_translation
    matrix = Larb::Mat4.trs(Larb::Vec3.new(1, 2, 3), Larb::Quat.from_axis_angle(Larb::Vec3.up, Math::PI / 2), Larb::Vec3.new(2, 2, 2))
    assert_instance_of Larb::Vec3, matrix.transform_direction(Larb::Vec3.right)
    assert_true matrix.transform_direction(Larb::Vec3.right).near?(Larb::Vec3.new(0, 0, -2))
    [:transform_point, :transform_direction].each do |method|
      assert_raise(TypeError) { matrix.public_send(method, nil) }
    end
  end

  def test_transform_points
    matrix = Larb::Mat4.perspective(1.0, 1.5, 0.1, 10) * Larb::Mat4.translation(1, 2, -3)
    points = [Larb::Vec3[1, 2, 1], Struct.new(:x, :y, :z).new(-1, 0, 0.5), Larb::Vec3[0.1, 0, 0]]

    assert_equal points.map { |point| matrix.transform_point(point) }, matrix.transform_points(points)
    assert_equal [], matrix.transform_points([])
    assert_raise(TypeError) { matrix.transform_points(points.first) }
    assert_raise(TypeError) { matrix.transform_points([nil]) }
    assert_raise(ArgumentError) { matrix.transform_points([Larb::Vec3[0, 0, 3]]) }
  end

  def test_transform_points_while_reading_a_point_changes_everything
    matrix = Larb::Mat4.translation(1, 0, 0)
    points = []
    greedy = Object.new
    greedy.define_singleton_method(:x) { points.clear; matrix[12] = 99; GC.start; 1 }
    greedy.define_singleton_method(:y) { 2 }
    greedy.define_singleton_method(:z) { 3 }
    points.push(Larb::Vec3.zero, greedy, Larb::Vec3.zero)

    assert_equal [Larb::Vec3[1, 0, 0], Larb::Vec3[2, 2, 3]], matrix.transform_points(points)
  end

  private

  def assert_finite_close(expected, actual)
    assert actual.all?(&:finite?), actual.inspect
    expected.zip(actual).each { |a, b| assert_in_delta a, b, 1e-9 }
  end
end
