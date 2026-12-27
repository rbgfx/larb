# frozen_string_literal: true

module Larb
  # A half line. Each distance_to method returns the distance to the closest point of the
  # surface in front of the origin, or nil when the ray misses.
  class Ray
    attr_reader :origin, :direction

    # Returns the ray from the eye through a point of the image, counted from its top left
    # corner. The camera is the projection matrix times the view matrix.
    def self.through(x, y, width, height, camera)
      x = 2.0 * x / width - 1
      y = 1 - 2.0 * y / height
      near, far = camera.inverse.transform_points([Vec3.new(x, y, -1), Vec3.new(x, y, 1)])
      new(near, far - near)
    end

    def initialize(origin, direction)
      @origin = vec(origin).dup
      @direction = vec(direction).normalize
    end

    def at(distance) = @origin + @direction * distance

    def distance_to_plane(point, normal)
      normal = vec(normal)
      slope = @direction.dot(normal)
      return if slope.zero?

      distance = (vec(point) - @origin).dot(normal) / slope
      distance if distance >= 0
    end

    def distance_to_sphere(center, radius)
      path = vec(center) - @origin
      along = path.dot(@direction)
      half = radius * radius - (path - @direction * along).length_squared
      return if half.negative?

      half = Math.sqrt(half)
      [along - half, along + half].find { |distance| distance >= 0 }
    end

    # The box has its sides along the axes.
    def distance_to_box(min, max)
      min, max = vec(min), vec(max)
      enter, leave = -Float::INFINITY, Float::INFINITY
      [[@origin.x, @direction.x, min.x, max.x], [@origin.y, @direction.y, min.y, max.y],
       [@origin.z, @direction.z, min.z, max.z]].each do |origin, direction, low, high|
        if direction.zero?
          return if origin < low || origin > high

          next
        end
        first, last = [(low - origin) / direction, (high - origin) / direction].minmax
        enter = first if first > enter
        leave = last if last < leave
      end
      return if enter > leave || leave.negative?

      enter.negative? ? leave : enter
    end

    # Both sides of the triangle count.
    def distance_to_triangle(a, b, c)
      a = vec(a)
      first, second = vec(b) - a, vec(c) - a
      across = @direction.cross(second)
      determinant = first.dot(across)
      return if determinant.zero?

      path = @origin - a
      u = path.dot(across) / determinant
      return if u.negative? || u > 1

      along = path.cross(first)
      v = @direction.dot(along) / determinant
      return if v.negative? || u + v > 1

      distance = second.dot(along) / determinant
      distance if distance >= 0
    end

    def inspect = "Ray[#{@origin.inspect}, #{@direction.inspect}]"
    alias to_s inspect

    private

    # Accepts any object with x, y, and z, such as the vectors of Riggle.
    def vec(value)
      return value if value.is_a?(Vec3)
      raise TypeError, "expected a Larb::Vec3, got #{value.inspect}" unless value.respond_to?(:z)

      Vec3.new(value.x, value.y, value.z)
    end
  end
end
