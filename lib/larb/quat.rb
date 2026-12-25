# frozen_string_literal: true

module Larb
  class Quat
    # Returns the shortest rotation that turns one direction into the other.
    def self.between(from, to)
      from = from.normalize
      half = from + to.normalize
      if half.length_squared > 1e-20
        half = half.normalize
        axis = from.cross(half)
        return new(axis.x, axis.y, axis.z, from.dot(half))
      end

      # Every axis across opposite directions turns one into the other.
      axis = from.cross(from.x.abs < 0.8 ? Vec3.right : Vec3.up).normalize
      new(axis.x, axis.y, axis.z, 0)
    end
  end
end
