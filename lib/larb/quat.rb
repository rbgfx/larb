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

    # Returns the rotation turned by at most max_angle radians on the shortest way to the target.
    def rotate_toward(target, max_angle)
      raise ArgumentError, "max_angle must be finite and nonnegative" unless max_angle.finite? && max_angle >= 0

      turn = inverse * target
      angle = 2 * Math.atan2(Vec3.new(turn.x, turn.y, turn.z).length, turn.w.abs)
      angle <= max_angle ? target.dup : slerp(target, max_angle / angle)
    end
  end
end
