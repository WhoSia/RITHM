# frozen_string_literal: true

# RITHM-2.11 R66-T50 float64 full-release (dose 1) stationary cost of the
# (n, z) chain; mirrors T49 full_cost_float with a plain Gaussian solve.
require_relative 'r66_t50_exact'

module R66T50Cost
  S_F = R66T50Exact::S_F
  QB_F = R66T50Exact::QB_F
  BASELINE_F = R66T50Exact::BASELINE_F
  COST_F = R66T50Exact::COST_F

  module_function

  def clamp(x, lo, hi)
    [[x, lo].max, hi].min
  end

  def solve_float(a, b)
    n = a.size
    m = a.each_with_index.map { |row, i| row + [b[i]] }
    n.times do |i|
      piv = (i...n).max_by { |r| m[r][i].abs }
      return nil if m[piv][i].abs < 1e-300
      m[i], m[piv] = m[piv], m[i]
      v = m[i][i]
      (i..n).each { |j| m[i][j] /= v }
      n.times do |r|
        next if r == i
        f = m[r][i]
        next if f == 0.0
        (i..n).each { |j| m[r][j] -= f * m[i][j] }
      end
    end
    m.map { |row| row[n] }
  end

  def full_cost_float(qs, ws, rho)
    k = qs.size
    a = qs.map { |q| S_F / q }
    b = S_F / QB_F
    size = 3 * k
    p = Array.new(size) { Array.new(size, 0.0) }
    3.times do |n|
      k.times do |z|
        probs = Array.new(n, a[z]) + Array.new(2 - n, b)
        [[0, 0], [0, 1], [1, 0], [1, 1]].each do |sw|
          pr = 1.0
          probs.zip(sw).each { |x, kk| pr *= kk == 1 ? x : 1.0 - x }
          nxt = 0
          sw.each_with_index { |kk, j| nxt += j < n ? (kk == 1 ? 0 : 1) : (kk == 1 ? 1 : 0) }
          k.times do |zz|
            p[n * k + z][nxt * k + zz] += pr * ((1.0 - rho) * ws[zz] + (z == zz ? rho : 0.0))
          end
        end
      end
    end
    mat = Array.new(size) do |i|
      Array.new(size) { |j| p[j][i] - (i == j ? 1.0 : 0.0) }
    end
    mat[-1] = Array.new(size, 1.0)
    rhs = Array.new(size, 0.0)
    rhs[-1] = 1.0
    pi = solve_float(mat, rhs)
    return Float::NAN if pi.nil?
    total = 0.0
    3.times { |n| k.times { |z| total += pi[n * k + z] * COST_F[n] } }
    total
  end
end
