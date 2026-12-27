# frozen_string_literal: true

module Larb
  # The space that a camera sees. The camera is the projection matrix times the view matrix.
  class Frustum
    def initialize(camera)
      x, y, z, w = camera.to_a.each_slice(4).to_a.transpose
      # A point is inside when -w <= x, y, z <= w after the camera transformed it.
      planes = [x, y, z].flat_map { |axis| [w.zip(axis).map(&:sum), w.zip(axis).map { |far, near| far - near }] }
      @planes = planes.map { |a, b, c, d| [a, b, c, d, Math.sqrt(a * a + b * b + c * c)] }
    end

    # Both methods return false only for what is outside. A shape near an edge can count as
    # inside although no part of it is.
    def intersects_sphere?(center, radius)
      x, y, z = center.x, center.y, center.z
      @planes.none? { |a, b, c, d, length| a * x + b * y + c * z + d < -radius * length }
    end

    # The box has its sides along the axes.
    def intersects_box?(min, max)
      @planes.none? do |a, b, c, d|
        a * (a.negative? ? min.x : max.x) + b * (b.negative? ? min.y : max.y) + c * (c.negative? ? min.z : max.z) + d < 0
      end
    end
  end
end
