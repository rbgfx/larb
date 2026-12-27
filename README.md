<h1 align="center">Larb</h1>

<p align="center">Linear algebra for 2D and 3D graphics in Ruby.</p>

<p align="center">
  <a href="https://rubygems.org/gems/larb"><img src="https://badge.fury.io/rb/larb.svg" alt="Gem Version"></a>
  <a href="https://rubygems.org/gems/larb"><img src="https://img.shields.io/gem/dt/larb?label=downloads" alt="Downloads"></a>
  <a href="https://www.ruby-lang.org/"><img src="https://img.shields.io/badge/ruby-%3E%3D3.1-CC342D?logo=ruby&amp;logoColor=white" alt="Ruby Version"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-750014.svg" alt="License"></a>
</p>

[Features](#features) · [Installation](#installation) · [Usage](#usage) · [Value and Input Behavior](#value-and-input-behavior)

***

Larb provides vector, matrix, quaternion, and color types for graphics and mathematical computations.

## Features

- Vec2/3/4 vectors, matrix types, and affine transforms.
- Quaternions and dual quaternions for rotation and skinning math.
- Rays that find planes, spheres, boxes, and triangles.
- Smooth paths through points, for cameras and moving things.
- Color construction, interpolation, and hexadecimal conversion.

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'larb'
```

And then execute:

```bash
bundle install
```

Or install it yourself as:

```bash
gem install larb
```

### Requirements

- Ruby 3.1 or newer.
- A C compiler and Ruby development headers are required to build the native extension.

## Usage

```ruby
require 'larb'

# Vectors
v2 = Larb::Vec2.new(1, 2)
v3 = Larb::Vec3.new(1, 2, 3)
v4 = Larb::Vec4.new(1, 2, 3, 1)

# Vector operations
sum = v3 + Larb::Vec3.new(4, 5, 6)
dot = v3.dot(Larb::Vec3.new(1, 0, 0))
cross = v3.cross(Larb::Vec3.up)
normalized = v3.normalize

# Pattern matching
Larb::Vec3[1, 2, 3] => { x:, z: }

# Matrices
identity = Larb::Mat4.identity
translation = Larb::Mat4.translation(10, 20, 30)
rotation = Larb::Mat4.rotation_y(Math::PI / 4)
scale = Larb::Mat4.scaling(2, 2, 2)

# Matrix multiplication
transform = translation * rotation * scale
transformed_point = transform * v4
position = transform.transform_point(v3)
direction = transform.transform_direction(v3)

# Quaternions
quat = Larb::Quat.from_axis_angle(Larb::Vec3.up, Math::PI / 2)
rotated = quat * Larb::Vec3.new(1, 0, 0)
slope = Larb::Quat.between(Larb::Vec3.up, Larb::Vec3.new(1, 3, 0)) # stands a model on a slope

# Colors
red = Larb::Color.red
custom = Larb::Color.new(0.5, 0.3, 0.8, 1.0)
hex_color = Larb::Color.from_hex("#ff8800")
rainbow = Array.new(12) { |index| Larb::Color.from_hsv(index / 12.0, 0.8, 1) } # hue from 0 to 1
blended = red.to_linear.lerp(hex_color.to_linear, 0.5).to_srgb
```

### Picking with the mouse

`Ray.through` turns a pixel into a ray in world space. Each `distance_to` method
returns how far away the ray meets a shape, or `nil` when it misses:

```ruby
width, height = 800, 600
mouse_x, mouse_y = 400, 300
projection = Larb::Mat4.perspective(Math::PI / 4, width.fdiv(height), 0.1, 100)
view = Larb::Mat4.look_at(Larb::Vec3[0, 0, 5], Larb::Vec3.zero, Larb::Vec3.up)

ray = Larb::Ray.through(mouse_x, mouse_y, width, height, projection * view)
distance = ray.distance_to_sphere(Larb::Vec3.zero, 1)
puts "hit at #{ray.at(distance)}" if distance
```

The other shapes are `distance_to_plane(point, normal)`, `distance_to_box(min, max)` with
sides along the axes, and `distance_to_triangle(a, b, c)`. To pick one of several
objects, take the one with the smallest distance. To test a box or a mesh that was
moved by a matrix, move the ray into its space instead. Distances then count in the
units of that space:

```ruby
model = Larb::Mat4.trs(Larb::Vec3[0, 0, -2], Larb::Quat.from_axis_angle(Larb::Vec3.up, 0.5), Larb::Vec3.one)
into = model.inverse
local = Larb::Ray.new(into.transform_point(ray.origin), into.transform_direction(ray.direction))
local.distance_to_box(Larb::Vec3[-1, -1, -1], Larb::Vec3[1, 1, 1])
```

`Larb::Ray.new(origin, direction)` makes a ray from any point, for example to find the
ground below a character. The shapes and the origin can be any objects with `x`, `y`,
and `z`, such as the vectors of [Riggle](https://github.com/rbgfx/riggle).

### Following a target

`move_toward` moves a `Vec2` or `Vec3` closer to a target by at most a distance, and stops exactly there.
`rotate_toward` turns a `Quat` by at most an angle, the short way round. Multiply a speed by the time
since the last frame, so that the movement does not depend on the frame rate:

```ruby
seconds = 1 / 60.0
enemy = Larb::Vec3.new(0, 0, 0)
player = Larb::Vec3.new(8, 0, -6)
facing = Larb::Quat.identity

enemy = enemy.move_toward(player, 3.0 * seconds) # 3 units per second
facing = facing.rotate_toward(Larb::Quat.between(Larb::Vec3.forward, player - enemy), Math::PI * seconds)
```

`clamp` keeps a `Vec2` or `Vec3` inside of an area. The limits are vectors, or numbers for all parts:

```ruby
enemy = enemy.clamp(Larb::Vec3.new(-10, 0, -10), Larb::Vec3.new(10, 0, 10))
```

### Moving along a path

`Path` is a smooth curve through `Vec2` or `Vec3` points. `at` takes the distance from the first
point, so that the speed stays the same between near and distant points. `direction_at` is the
way ahead:

```ruby
path = Larb::Path.new([Larb::Vec3[0, 1, 8], Larb::Vec3[6, 2, 2], Larb::Vec3[0, 4, -6]])
eye = path.at(2.0 * 1.5) # 2 units per second, after 1.5 seconds
view = Larb::Mat4.look_at(eye, eye + path.direction_at(2.0 * 1.5), Larb::Vec3.up)
finished = 2.0 * 1.5 >= path.length
```

`closed: true` leads the path back to its first point, and larger distances go around again.

### Labels on 3D objects

`Mat4#project` is the opposite of `Ray.through`. It returns the pixel at which a point
appears, for example to draw a name above a character:

```ruby
camera = projection * view
place = camera.project(Larb::Vec3[0, 1.2, 0], width, height)
puts "label at #{place.x.round}, #{place.y.round}" if place
```

The result is `nil` for a point behind the camera, and lies outside of the image for a
point beside it. Its `z` grows from 0 at the near side of the view to 1 at the far side.

### Skipping what the camera does not see

`Frustum` is the space that a camera sees. Test the box around each model before you
draw it. With the model matrix included, the box counts in the space of the model:

```ruby
camera = Larb::Mat4.perspective(Math::PI / 4, 16.0 / 9, 0.1, 100) *
         Larb::Mat4.look_at(Larb::Vec3[0, 0, 5], Larb::Vec3.zero, Larb::Vec3.up)
low, high = Larb::Vec3[-1, -1, -1], Larb::Vec3[1, 1, 1]

visible = [0, 20, -1].select do |x|
  Larb::Frustum.new(camera * Larb::Mat4.translation(x, 0, 0)).intersects_box?(low, high)
end
p visible # => [0, -1]
```

`Frustum.new(camera).intersects_sphere?(center, radius)` tests a sphere in world space.
Both methods return `false` only for what is outside, so a shape near an edge can count
as visible although it is not. The corners and the center can be any objects with `x`, `y`,
and `z`, such as the `bounds` of a Riggle model.

### Posing a skeleton

Keep the rotation of each bone in a quaternion. `slerp` blends two poses, and
`Mat4.trs` turns the result into a matrix that a parent passes on to its children:

```ruby
bones = [[nil, Larb::Vec3.zero], [0, Larb::Vec3.up], [1, Larb::Vec3.up]] # parent and offset
wave = [0.2, 0.8, 0.5].map { |angle| Larb::Quat.from_axis_angle(Larb::Vec3.back, angle) }
bow = [0.3, -0.9, -0.4].map { |angle| Larb::Quat.from_euler(angle, 0, 0) }
pose = wave.zip(bow).map { |from, to| from.slerp(to, 0.25) }

world = []
bones.each_with_index do |(parent, offset), index|
  local = Larb::Mat4.trs(offset, pose[index], Larb::Vec3.one)
  world << (parent ? world[parent] * local : local)
end
hand = world.last.extract_translation
```

`from_euler` takes angles in radians and turns around the X, Y, and Z axis, in this order.

### Value and input behavior

All types support independent `dup`/`clone` copies and respect `freeze`, including
setters, indexed assignment, `normalize!`, and reinitialization. Failed numeric
conversion during reinitialization leaves the components unchanged.

Values of the same class with equal components are the same `Hash` key and are
merged by `uniq`. Freeze a value before you use it as a key, or call `rehash`
after you change it. Every type works with `Marshal`, for deep copies and for
passing values between processes.

Numeric arguments use Ruby's native numeric conversion. Strings and explicit
`nil` are rejected with `TypeError`; omitted optional arguments retain their
defaults. Array constructors require exactly 4 (`Mat2`), 6 (`Mat2d`), 9 (`Mat3`),
16 (`Mat4`), or 8 (`Quat2`) components. Unsupported multiplication operands raise
`TypeError`; every type supports multiplication by a number on either side.

`near?` uses an absolute tolerance (default `1e-6`) that must be finite and
positive. NaN components never compare near another value. Normalization uses
scaled components to handle very large and very small finite values; zero-length
or non-finite inputs raise `ArgumentError`. `length_squared` can still overflow
or underflow when the squared result is outside the range of a Float.

Direction operations (`Vec2#project`, `Vec3#project`, `reject`, `angle_between`, and `slerp`)
reject a zero or non-finite direction with `ArgumentError`. `Vec3#slerp`
interpolates direction along an arc and length linearly; its endpoint lengths
and interpolation parameter must be finite. Opposite directions use a
deterministic perpendicular direction to select an arc. `clamp_length` requires
a finite, nonnegative limit. Degenerate `Mat4.look_at` and `Quat.look_rotation`
inputs also raise `ArgumentError`.

`Quat.look_rotation(direction)` turns the positive Z axis, `Vec3.back`, to the
direction. Cameras and glTF lights look along the negative one, `Vec3.forward`.
For them, pass the opposite direction:

```ruby
eye = Larb::Vec3[4, 2, 6]
target = Larb::Vec3[0, 1, 0]
rotation = Larb::Quat.look_rotation(eye - target)
rotation * Larb::Vec3.forward # => the direction from the eye to the target
```

`Quat#lerp`, `Quat#slerp`, and `Quat2#lerp` choose the shorter rotation path,
including between `q` and `-q`. Dual quaternion normalization enforces both unit
real length and real/dual orthogonality. Quaternion rotation factories and
matrix/point conversion APIs expect unit rotations; normalize manually
constructed quaternions before using them as rotations.

Matrices are column-major. `to_a`, `[]`, and the array constructors go down the first
column first, so the translation of a `Mat4` is at the indices 12, 13, and 14.
`Mat4.trs` composes `translation * rotation * scale`. `Mat4` and `Mat2d`
scale/rotation extraction support finite affine transforms with nonzero scales
and no shear (normalized-column dot tolerance `1e-6`). Reflections are assigned
to the X scale, so the extracted values reconstruct the original transform;
the original individual scale signs are not uniquely recoverable. Unsupported
decompositions raise `ArgumentError`. Matrix inversion uses scaled pivoting;
singular, numerically singular, non-finite, or non-finitely representable inverse
results raise `RuntimeError`.

`Mat4#transform_point` applies the whole matrix and divides by `w`.
`Mat4#transform_points` does the same for an array of points, in about half the time.
`Mat4#transform_direction` ignores translation and does not normalize the result.
Transform surface normals with `Mat3.normal_from_mat4` instead.

`Vec4#perspective_divide` requires finite, nonzero `w` and raises `ArgumentError`
otherwise. Use `xyz` to read a direction vector's three spatial components.

`Color` stores components as given. `to_linear` decodes sRGB components for
lighting and blending, and `to_srgb` encodes linear components for display. Both
keep alpha unchanged.

`Color.from_hex` accepts 3, 4, 6, or 8 hexadecimal digits, optionally prefixed with one
`#`; malformed strings raise `ArgumentError`. `to_bytes` and `to_hex` clamp
components to `[0, 1]` before rounding: infinities saturate to the corresponding
endpoint and NaN raises `ArgumentError`.

## Development

```bash
# Install dependencies
bundle install

# Compile native extension
bundle exec rake compile

# Run tests
bundle exec rake test
```

## Contributing

Bug reports and pull requests are welcome at [rbgfx/larb](https://github.com/rbgfx/larb).

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
