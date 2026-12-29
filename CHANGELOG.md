# Changelog

## 1.8.0 - 2026-12-29

- Added: the classes work inside of a `Ractor`. Every method raised a `Ractor::UnsafeError` there.

## 1.7.0 - 2026-12-28

- Explain a field of view in degrees, and distances that are 0 or equal, in `Mat4.perspective`. The matrix turned the picture upside down, or had no depth.
- Explain empty ranges in `Mat4.orthographic` and `Mat4.frustum`, which filled the matrix with infinities.
- Explain equal points and a parallel `up` in `Mat4.look_at`, and arrays in place of a `Vec3`, also in `Ray`. Values without coordinates raise a `TypeError` as in `Vec3#dot`, no longer a `NoMethodError`.
- Make `Frustum#intersects_sphere?` about 20% faster.
- Name the wrong axis in the errors of `Mat4.rotation` and `Quat.from_axis_angle`.
- Read short colors such as `#f80` and `#f808` with `Color.from_hex`, and show the wrong value in its errors.
- Describe which axis `Quat.look_rotation` turns to the direction.
- Add RBS signatures, also for `2 * vector`.

## 1.6.0 - 2026-12-26

- Take vectors, colors, and quaternions apart with pattern matching, as in `position => { x:, z: }`.
- Keep a `Vec2` or `Vec3` inside of an area with `clamp`.

## 1.5.0 - 2026-12-26

- Add `Path`, a smooth curve through points that cameras and other things follow at a steady speed.

## 1.4.0 - 2026-12-25

- Add `move_toward` to `Vec2` and `Vec3`, and `Quat#rotate_toward`, for enemies, cameras, and other things that follow a target at a steady speed.

## 1.3.0 - 2026-12-25

- Add `floor`, `ceil`, `round`, `abs`, `min`, `max`, `project`, and `reject` to `Vec2`, as `Vec3` has them. `(position / 16).floor` is the tile that a position is in.

## 1.2.0 - 2026-12-25

- Add `Quat.between` for the shortest rotation from one direction to another, for example to place a model on a slope.
- Add `Color.from_hsv` and `Color#to_hsv`.
- Add `Mat4#project` for the pixel at which a point appears, for example to draw a name above a character.
- Add `Ray`, which finds the distance to planes, spheres, boxes, and triangles, and `Ray.through` for the pixel below the mouse.
- Add `Mat4#transform_points` for an array of points, which takes about half the time of `transform_point` for each.
- Add `Frustum`, which tells whether a camera sees a box or a sphere, to skip models that are outside of the image.

## 1.1.0 - 2026-12-24

- Fix `Quat#to_euler` at a pitch of 90 degrees, where the angles described a different rotation.
- Resolve small angles in `Vec3#angle_between`, which returned 0 below about 1e-8 radians.
- Show components in `Mat4#to_s`, as every other type does.
- Speed up operations between vectors, matrices, and quaternions by reading operands directly.
- Allocate values without a separate native buffer on Ruby 3.3 and later, which speeds up every operation that returns a new value.
- Add `Mat4#transform_point` and `Mat4#transform_direction`, which return a `Vec3`.
- Add `Color#to_linear` and `Color#to_srgb`.
- Accept a number on the left of a multiplication, as in `2 * vector`.
- Compare every type by components in `eql?` and `hash`, so equal values work with `Hash`, `Set`, and `Array#uniq`. A hash that kept equal vectors apart, or whose keys you change later, needs `compare_by_identity`.
- Support `Marshal` for every type.

## 1.0.2 - 2026-09-25

- Fix installation of the native extension for WASI.

## 1.0.1 - 2026-09-09

- Preserve native components in `dup`/`clone` and enforce `freeze` on all mutations.
- Correct indexed Vec2 assignment, transform composition, quaternion interpolation, dual quaternion normalization/inversion, and reflection decomposition.
- Stabilize lengths, normalization, matrix inversion, and small axis-angle rotations; prevent NaN values from passing approximate comparisons.
- Validate constructor inputs, multiplication operands, tolerances, degenerate directions, length limits, perspective division, and hexadecimal colors.
- Clamp color components before integer conversion and preserve IEEE floating-point behavior in native builds.

## 1.0.0 - 2026-01-10

- Reimplemented in C for better performance.

## 0.1.0 - 2026-01-02

- Initial release.
