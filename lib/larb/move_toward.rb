# frozen_string_literal: true

module Larb
  module MoveToward
    # Returns the point that is max_distance closer to the target, or the target when it is not farther away.
    def move_toward(target, max_distance)
      step = (target - self).clamp_length(max_distance)
      distance(target) <= max_distance ? target.dup : self + step
    end
  end
  private_constant :MoveToward

  Vec2.include(MoveToward)
  Vec3.include(MoveToward)
end
