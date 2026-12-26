# frozen_string_literal: true

module Larb
  module Clamp
    # Keeps each part between two limits, which are numbers or vectors.
    def clamp(low, high)
      low, high = [low, high].map { |limit| limit.is_a?(Numeric) ? self.class.new(*to_a.map { limit }) : limit }
      kept = max(low).min(high)
      raise ArgumentError, "the lower limit must not be greater than the upper limit" unless low.min(high) == low

      kept
    end
  end
  private_constant :Clamp

  Vec2.include(Clamp)
  Vec3.include(Clamp)
end
