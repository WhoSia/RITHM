# frozen_string_literal: true

# RITHM-2.11 R66-T50 exact frozen objects in native Ruby Rational arithmetic:
# the two T49 worlds H and K, their gate moments, the T43/T49 two-point fiber
# inversions and the exact 6-state full-release stationary cost.
module R66T50Exact
  S = Rational(1, 10)
  QB = Rational(3, 10)
  BASELINE = Rational(33, 20)
  COST = [Rational(2, 5), Rational(11, 10), Rational(4)].freeze
  WORLD_H = [[Rational(1, 10), Rational(1, 4)], [Rational(1, 2), Rational(3, 4)]].freeze
  WORLD_K = [[Rational(1, 5), Rational(3, 7)], [Rational(11, 20), Rational(4, 7)]].freeze
  WORLDS = { 'H' => WORLD_H, 'K' => WORLD_K }.freeze
  S_F = 0.1
  QB_F = 0.3
  BASELINE_F = 1.65
  COST_F = [0.4, 1.1, 4.0].freeze

  module_function

  def moments(world)
    [world.sum { |q, w| w * q }, world.sum { |q, w| w * q * q }, world.sum { |q, w| w / q }]
  end

  def invert_from_u(m1, m2, u)
    s_sum = (u * m2 - m1) / (u * m1 - 1)
    prod = m1 * s_sum - m2
    disc = s_sum * s_sum - 4 * prod
    r = Rational(Integer.sqrt(disc.numerator), Integer.sqrt(disc.denominator))
    raise ArgumentError, 'non-rational discriminant' unless r * r == disc
    q1 = (s_sum - r) / 2
    q2 = (s_sum + r) / 2
    w = (q2 - m1) / (q2 - q1)
    [[q1, w], [q2, 1 - w]]
  end

  def boundary_law(m1, m2)
    q2 = (m2 - S * S) / (m1 - S) - S
    w = (q2 - m1) / (q2 - S)
    [[S, w], [q2, 1 - w]]
  end

  def solve_linear(matrix, rhs)
    size = matrix.size
    a = matrix.each_with_index.map { |row, i| row + [rhs[i]] }
    size.times do |i|
      pivot = (i...size).find { |j| a[j][i] != 0 } or raise 'singular'
      a[i], a[pivot] = a[pivot], a[i]
      v = a[i][i]
      a[i] = a[i].map { |x| x / v }
      size.times do |j|
        next if j == i || a[j][i] == 0
        f = a[j][i]
        a[j] = a[j].zip(a[i]).map { |x, y| x - f * y }
      end
    end
    a.map(&:last)
  end

  # Exact stationary cost of full release (dose 1) for a gate law [(q, w), ...].
  def exact_cost(world, dose, rho)
    k = world.size
    states = (0...3).flat_map { |n| (0...k).map { |z| [n, z] } }
    idx = states.each_with_index.to_h { |s, i| [s, i] }
    size = 3 * k
    m = Array.new(size) { Array.new(size, Rational(0)) }
    states.each_with_index do |(n, z), i|
      q = world[z][0]
      a = S * (q + dose * (1 - q)) / q
      b = S * (QB + dose * (1 - QB)) / QB
      probs = Array.new(n, a) + Array.new(2 - n, b)
      [[0, 0], [0, 1], [1, 0], [1, 1]].each do |sw|
        p = Rational(1)
        probs.zip(sw).each { |x, kk| p *= kk == 1 ? x : 1 - x }
        nxt = 0
        sw.each_with_index { |kk, j| nxt += j < n ? (kk == 1 ? 0 : 1) : (kk == 1 ? 1 : 0) }
        k.times do |zz|
          kz = (1 - rho) * world[zz][1] + (z == zz ? rho : 0)
          m[i][idx[[nxt, zz]]] += p * kz
        end
      end
    end
    a_mat = Array.new(size) do |i|
      Array.new(size) { |j| m[j][i] - (i == j ? 1 : 0) }
    end
    a_mat[-1] = Array.new(size, Rational(1))
    rhs = Array.new(size, Rational(0))
    rhs[-1] = Rational(1)
    pi = solve_linear(a_mat, rhs)
    pi.each_with_index.sum { |v, i| v * COST[states[i][0]] }
  end
end
