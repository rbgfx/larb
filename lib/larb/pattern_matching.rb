# frozen_string_literal: true

module Larb
  # Lets `case` and `=>` take values apart, as in `position => [x, y, z]` and `position => { x:, z: }`.
  { Vec2 => %i[x y], Vec3 => %i[x y z], Vec4 => %i[x y z w], Color => %i[r g b a], Quat => %i[x y z w] }.each do |type, names|
    type.class_eval do
      alias_method :deconstruct, :to_a
      # A Ractor cannot call methods that define_method made.
      class_eval("def deconstruct_keys(_names) = #{names}.zip(to_a).to_h", __FILE__, __LINE__)
    end
  end
end
