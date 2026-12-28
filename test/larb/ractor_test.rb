# frozen_string_literal: true

require "test_helper"

class RactorTest < Test::Unit::TestCase
  test "the classes work inside of a Ractor" do
    omit("needs Ractor#value") unless defined?(Ractor) && Ractor.method_defined?(:value)

    script = <<~RUBY
      Warning[:experimental] = false
      module Work
        def self.call(number)
          view = Larb::Mat4.look_at(Larb::Vec3.new(number, 2, 3), Larb::Vec3.zero, Larb::Vec3.up)
          turned = Larb::Quat.from_euler(1, 2, number).to_mat4 * view * Larb::Vec4.new(1, 2, 3, 1)
          case turned
          in { x:, w: } then [x, w, Larb::Color.from_hsv(0.1 * number, 1, 1).to_hex, (2 * Larb::Vec2.new(1, number)).to_a]
          end
        end
      end
      print Array.new(3) { |number| Ractor.new(number) { |copy| Work.call(copy) } }.map(&:value) == Array.new(3) { |number| Work.call(number) }
    RUBY
    paths = $LOAD_PATH.grep(/larb/).flat_map { |path| ["-I", path] }
    assert_equal "true", IO.popen([RbConfig.ruby, *paths, "-rlarb", "-e", script], err: %i[child out], &:read)
  end
end
