# frozen_string_literal: true

# RITHM-2.11 R66-T46 exact persistence laws in native Ruby Rational arithmetic:
# the Ruby mainline implementation of the exact core of
# r66_t46_finite_persistence.py (transition matrix, stationary distribution and
# stationary full-release cost). The Python module remains the registered
# receipt source; R66_T46_RESULTS.json is reproduced field for field.
module R66T46Exact
  S = Rational(1, 10)
  QB = Rational(3, 10)
  COST = [Rational(2, 5), Rational(11, 10), Rational(4)].freeze
  BASELINE = Rational(33, 20)
  WORLD_H = [[Rational(1, 10), Rational(1, 4)], [Rational(1, 2), Rational(3, 4)]].freeze
  SWITCHES = [[0, 0], [0, 1], [1, 0], [1, 1]].freeze

  module_function

  # Python str(Fraction) form: integer when the denominator is 1, else p/q.
  def rat(x)
    x.denominator == 1 ? x.numerator.to_s : "#{x.numerator}/#{x.denominator}"
  end

  # 6-state (n, z) transition matrix; rows sum to one. rho must be in [0, 1).
  def transition(world, dose, rho)
    raise ArgumentError, 'rho must be in [0, 1)' unless rho >= 0 && rho < 1
    k = world.size
    states = (0...3).flat_map { |n| (0...k).map { |z| [n, z] } }
    m = Array.new(states.size) { Array.new(states.size, Rational(0)) }
    states.each_with_index do |(n, z), i|
      q = world[z][0]
      a = S * (q + dose * (1 - q)) / q
      b = S * (QB + dose * (1 - QB)) / QB
      probs = Array.new(n, a) + Array.new(2 - n, b)
      SWITCHES.each do |sw|
        p = probs.zip(sw).reduce(Rational(1)) { |acc, (x, kk)| acc * (kk == 1 ? x : 1 - x) }
        nxt = sw.each_with_index.sum { |kk, j| j < n ? (kk == 1 ? 0 : 1) : (kk == 1 ? 1 : 0) }
        k.times do |zz|
          m[i][nxt * k + zz] += p * ((1 - rho) * world[zz][1] + (z == zz ? rho : 0))
        end
      end
    end
    [m, states]
  end

  # Exact stationary distribution by Gaussian elimination (normalisation last row).
  def stationary(m)
    size = m.size
    a = Array.new(size) { |i| Array.new(size) { |j| m[j][i] - (i == j ? 1 : 0) } + [Rational(0)] }
    a[-1] = Array.new(size, Rational(1)) + [Rational(1)]
    size.times do |i|
      piv = (i...size).find { |j| a[j][i] != 0 } or raise 'singular'
      a[i], a[piv] = a[piv], a[i]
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

  def stationary_cost(world, dose, rho)
    m, states = transition(world, dose, rho)
    pi = stationary(m)
    pi.each_with_index.sum { |v, i| v * COST[states[i][0]] }
  end
end
