# frozen_string_literal: true

module Larb
  class Mat4
    # Returns where a point appears in an image, counted from its top left corner, for a camera that is the
    # projection matrix times the view matrix. The z of the result grows from 0 at the near side of the view to 1 at
    # the far side. A point behind the eye has no place and returns nil.
    def project(point, width, height)
      clip = self * Vec4.new(point.x, point.y, point.z, 1)
      return unless clip.w.positive?

      x, y, z = clip.perspective_divide.to_a
      Vec3.new((x + 1) / 2 * width, (1 - y) / 2 * height, (z + 1) / 2)
    end
  end
end
