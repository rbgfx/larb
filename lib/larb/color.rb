# frozen_string_literal: true

module Larb
  class Color
    # Takes the hue as a share of the color wheel: 0 is red, 1/3 green, 2/3 blue, and 1 red again.
    def self.from_hsv(hue, saturation, value, alpha = 1.0)
      red, green, blue = [5, 3, 1].map do |offset|
        position = (offset + hue * 6.0) % 6
        value - value * saturation * [position, 4 - position, 1].min.clamp(0, 1)
      end
      new(red, green, blue, alpha)
    end

    # Returns hue, saturation, and value from 0 to 1. Grays have the hue 0.
    def to_hsv
      low, high = [r, g, b].minmax
      range = high - low
      return [0.0, 0.0, high] if range.zero?

      hue = if high == r then (g - b) / range % 6
            elsif high == g then (b - r) / range + 2
            else (r - g) / range + 4
            end
      [hue / 6, range / high, high]
    end
  end
end
