# frozen_string_literal: true

module Larb
  # A smooth curve through points, which are all Vec2 or all Vec3. Positions on it are distances from the
  # first point, so that equal steps have equal lengths wherever the points are.
  class Path
    SAMPLES = 128
    private_constant :SAMPLES

    attr_reader :length

    # A closed path leads back to its first point.
    def initialize(points, closed: false)
      points = points.map(&:dup).chunk_while { |left, right| left == right }.map(&:first)
      points.pop if closed && points.length > 1 && points.first == points.last
      raise ArgumentError, "a path needs two different points" if points.length < 2

      @closed = closed
      @curves = curves(points)
      samples = @curves.flat_map { |curve| Array.new(SAMPLES) { |index| point(curve, index.fdiv(SAMPLES)) } } << point(@curves.last, 1.0)
      @distances = samples.each_cons(2).each_with_object([0.0]) { |(from, to), sums| sums << sums.last + from.distance(to) }
      @length = @distances.last
    end

    # A distance beyond an end stays at that end, or goes on around a closed path.
    def at(distance)
      distance = @closed ? distance % @length : distance.clamp(0, @length)
      index = (@distances.bsearch_index { |sum| sum > distance } || @distances.length - 1) - 1
      from, to = @distances[index, 2]
      curve, sample = index.divmod(SAMPLES)
      point(@curves[curve], (sample + (distance - from) / (to - from)) / SAMPLES)
    end

    # The unit vector in which the path goes on.
    def direction_at(distance)
      step = @length / 10_000
      distance = distance.clamp(0, @length - step) unless @closed
      (at(distance + step) - at(distance)).normalize
    end

    private

    # Centripetal Catmull-Rom curves, which make no loops between points that are close to each other.
    # Each is the start, the end, and the speeds there.
    def curves(points)
      around = if @closed
        [points.last, *points, *points.first(2)]
      else
        [points[0] * 2 - points[1], *points, points[-1] * 2 - points[-2]]
      end
      around.each_cons(4).map do |before, from, to, after|
        first, middle, last = [before, from, to, after].each_cons(2).map { |left, right| Math.sqrt(left.distance(right)) }
        way = to - from
        [from, to, way + ((from - before) * (1 / first) - (to - before) * (1 / (first + middle))) * middle,
         way + ((after - to) * (1 / last) - (after - from) * (1 / (middle + last))) * middle]
      end
    end

    def point((from, to, start, finish), share)
      square = share * share
      cube = square * share
      from * (2 * cube - 3 * square + 1) + start * (cube - 2 * square + share) + to * (3 * square - 2 * cube) + finish * (cube - square)
    end
  end
end
