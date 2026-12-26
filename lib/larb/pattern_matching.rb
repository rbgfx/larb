# frozen_string_literal: true

module Larb
  # Lets `case` and `=>` take values apart, as in `position => [x, y, z]` and `position => { x:, z: }`.
  { Vec2 => %i[x y], Vec3 => %i[x y z], Vec4 => %i[x y z w], Color => %i[r g b a], Quat => %i[x y z w] }.each do |type, names|
    type.class_eval do
      alias_method :deconstruct, :to_a
      define_method(:deconstruct_keys) { |_names| names.zip(to_a).to_h }
    end
  end
end
