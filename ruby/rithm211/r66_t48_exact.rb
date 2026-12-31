# frozen_string_literal: true

# RITHM-2.11 R66-T48 exact lag-1 time-link laws in native Ruby Rational arithmetic.
# This is the Ruby mainline implementation of the exact part of
# r66_t48_time_link_sensor.py (dose/rho transition tables, stationary laws and
# delta-method precisions); the Python module remains the registered receipt source.
module R66T48Exact
  S = Rational(1, 10)
  QB = Rational(3, 10)
  COST = [Rational(2, 5), Rational(11, 10), Rational(4)].freeze
  BASELINE = Rational(33, 20)
  WORLD_H = [[Rational(1, 10), Rational(1, 4)], [Rational(1, 2), Rational(3, 4)]].freeze
  DOSE_GRID = [Rational(1, 4), Rational(1, 2), Rational(1)].freeze
  RHO_GRID = [Rational(0), Rational(1, 4), Rational(1, 2), Rational(3, 4), Rational(9, 10)].freeze
  STATES = (0..2).flat_map { |n| (0..1).map { |z| [n, z] } }.freeze
  SWITCH_PATTERNS = [[0, 0], [0, 1], [1, 0], [1, 1]].freeze
  METRICS = %i[m2 Au Au2 m1 Cu Cu2 AC].freeze

  module_function

  def switch_next(n, sw)
    nxt = 0
    sw.each_with_index do |k, i|
      nxt += if i < n
               k == 1 ? 0 : 1
             else
               k == 1 ? 1 : 0
             end
    end
    [nxt, sw[0] + sw[1]]
  end

  def switch_plans(dose)
    a = WORLD_H.map { |q, _| S * (q + dose * (1 - q)) / q }
    b = S * (QB + dose * (1 - QB)) / QB
    plans = []
    STATES.each_with_index do |(n, z), si|
      probs = Array.new(n, a[z]) + Array.new(2 - n, b)
      SWITCH_PATTERNS.each do |sw|
        p = probs.zip(sw).reduce(Rational(1)) { |acc, (x, k)| acc * (k == 1 ? x : 1 - x) }
        nxt, k = switch_next(n, sw)
        plans << [si, z, nxt, k, p]
      end
    end
    plans
  end

  def stationary(matrix)
    size = matrix.size
    a = Array.new(size) do |i|
      Array.new(size) { |j| matrix[j][i] - (i == j ? 1 : 0) } + [Rational(0)]
    end
    a[-1] = Array.new(size, Rational(1)) + [Rational(1)]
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

  def stationary_cost(dose, rho)
    m = Array.new(6) { Array.new(6, Rational(0)) }
    switch_plans(dose).each do |si, z, nxt, _k, p|
      2.times do |zz|
        kz = (1 - rho) * WORLD_H[zz][1] + (z == zz ? rho : 0)
        m[si][2 * nxt + zz] += p * kz
      end
    end
    pi = stationary(m)
    pi.each_with_index.sum { |v, i| v * COST[STATES[i][0]] }
  end

  def aug_tables(dose, rho)
    p_mat = Array.new(24) { Array.new(24, Rational(0)) }
    dp_mat = Array.new(24) { Array.new(24, Rational(0)) }
    tables = METRICS.to_h { |key| [key, Array.new(24) { Array.new(24, Rational(0)) }] }
    switch_plans(dose).each do |si, z, nxt, k, prob|
      2.times do |zz|
        kz = (1 - rho) * WORLD_H[zz][1] + (z == zz ? rho : 0)
        dkz = (z == zz ? 1 : 0) - WORLD_H[zz][1]
        sp = 2 * nxt + zz
        n = STATES[si][0]
        v = n == 2 ? Rational(k, 2) : Rational(0)
        knew = n == 2 ? 1 + k : 0
        4.times do |kprev|
          i = si * 4 + kprev
          j = sp * 4 + knew
          mass = prob * kz
          p_mat[i][j] += mass
          dp_mat[i][j] += prob * dkz
          if n == 2
            tables[:m2][i][j] += mass
            tables[:Au][i][j] += mass * v
            tables[:Au2][i][j] += mass * v * v
          end
          next unless kprev == 1
          tables[:m1][i][j] += mass
          tables[:Cu][i][j] += mass * v
          tables[:Cu2][i][j] += mass * v * v
          tables[:AC][i][j] += mass * v * v if n == 2
        end
      end
    end
    [p_mat, dp_mat, tables]
  end

  def reachable(p_mat)
    size = p_mat.size
    inc = Array.new(size) { |j| (0...size).sum { |i| p_mat[i][j] } }
    reach = (0...size).select { |j| inc[j] > 0 }.to_h { |j| [j, true] }
    changed = true
    while changed
      changed = false
      reach.keys.each do |i|
        size.times do |j|
          next unless p_mat[i][j] > 0 && !reach[j]
          reach[j] = true
          changed = true
        end
      end
    end
    reach.keys.sort
  end

  def solve_linear(matrix, rhs)
    size = matrix.size
    m = matrix.each_with_index.map { |row, i| row + [rhs[i]] }
    size.times do |i|
      pivot = (i...size).find { |j| m[j][i] != 0 } or raise 'singular'
      m[i], m[pivot] = m[pivot], m[i]
      v = m[i][i]
      m[i] = m[i].map { |x| x / v }
      size.times do |j|
        next if j == i || m[j][i] == 0
        f = m[j][i]
        m[j] = m[j].zip(m[i]).map { |x, y| x - f * y }
      end
    end
    m.map(&:last)
  end

  def stationary_restricted(p_mat)
    size = p_mat.size
    a = Array.new(size) { |i| Array.new(size) { |j| p_mat[j][i] - (i == j ? 1 : 0) } }
    a[-1] = Array.new(size, Rational(1))
    b = Array.new(size, Rational(0))
    b[-1] = Rational(1)
    solve_linear(a, b)
  end

  def exact_t48(dose, rho)
    p_mat, dp_mat, tables = aug_tables(dose, rho)
    r = reachable(p_mat)
    n = r.size

    sub = lambda do |m|
      Array.new(n) { |a| Array.new(n) { |b| m[r[a]][r[b]] } }
    end
    pr = sub.call(p_mat)
    dpr = sub.call(dp_mat)
    tr = tables.transform_values { |tab| sub.call(tab) }
    pi = stationary_restricted(pr)
    at = Array.new(n) { |a| Array.new(n) { |b| (a == b ? 1 : 0) - pr[b][a] } }
    at[-1] = Array.new(n, Rational(1))
    rhs = Array.new(n) { |b| (0...n).sum { |k| pi[k] * dpr[k][b] } }
    rhs[-1] = Rational(0)
    dpi = solve_linear(at, rhs)

    total = lambda do |tab, vec|
      (0...n).sum { |a| (0...n).sum { |b| vec[a] * tab[a][b] } }
    end
    mu = tr.transform_values { |tab| total.call(tab, pi) }
    dmu = tr.transform_values { |tab| total.call(tab, dpi) }
    pi2 = mu[:m2]
    p1 = mu[:m1]
    a_star = mu[:Au] / pi2
    da_star = (dmu[:Au] * pi2 - mu[:Au] * dmu[:m2]) / pi2**2
    c1 = mu[:Cu] / p1
    dc1 = (dmu[:Cu] * p1 - mu[:Cu] * dmu[:m1]) / p1**2

    cond = lambda do |tab, a, b|
      pr[a][b] != 0 ? tab[a][b] / pr[a][b] : Rational(0)
    end
    mh1 = Array.new(n) { |a| Array.new(n) { |b| cond.call(tr[:Au], a, b) - a_star * cond.call(tr[:m2], a, b) } }
    mh2 = Array.new(n) { |a| Array.new(n) { |b| cond.call(tr[:Cu], a, b) - c1 * cond.call(tr[:m1], a, b) } }
    sq1 = Array.new(n) do |a|
      Array.new(n) do |b|
        cond.call(tr[:Au2], a, b) - 2 * a_star * cond.call(tr[:Au], a, b) + a_star**2 * cond.call(tr[:m2], a, b)
      end
    end
    sq2 = Array.new(n) do |a|
      Array.new(n) do |b|
        cond.call(tr[:Cu2], a, b) - 2 * c1 * cond.call(tr[:Cu], a, b) + c1**2 * cond.call(tr[:m1], a, b)
      end
    end
    cr = Array.new(n) do |a|
      Array.new(n) do |b|
        cond.call(tr[:AC], a, b) - a_star * cond.call(tr[:Cu], a, b) - c1 * cond.call(tr[:Cu], a, b) +
          a_star * c1 * cond.call(tr[:m1], a, b)
      end
    end
    conds = [mh1, mh2]
    sqs = [sq1, sq2]
    h = (0..1).map do |idx|
      mm = conds[idx]
      bvec = Array.new(n) { |a| (0...n).sum { |b| pr[a][b] * mm[a][b] } }
      aa = Array.new(n) { |a| Array.new(n) { |b| (a == b ? 1 : 0) - pr[a][b] } }
      aa[-1] = Array.new(n, Rational(1))
      solve_linear(aa, bvec[0...n - 1] + [Rational(0)])
    end
    omega = lambda do |i, j|
      tot = Rational(0)
      n.times do |a|
        n.times do |b|
          next if pr[a][b] == 0
          mi = conds[i][a][b]
          mj = conds[j][a][b]
          second = i == j ? sqs[i][a][b] : cr[a][b]
          cov = second - mi * mj
          zi = mi + h[i][b] - h[i][a]
          zj = mj + h[j][b] - h[j][a]
          tot += pi[a] * pr[a][b] * (zi * zj + cov)
        end
      end
      tot
    end
    o11 = omega.call(0, 0)
    o22 = omega.call(1, 1)
    o12 = omega.call(0, 1)
    d1 = pi2 * da_star
    d2 = p1 * dc1
    det = o11 * o22 - o12 * o12
    q = (o22 * d1**2 - 2 * o12 * d1 * d2 + o11 * d2**2) / det
    c_a = Math.sqrt(o11.to_f) / d1.to_f.abs
    c_c = Math.sqrt(o22.to_f) / d2.to_f.abs
    c_j = Math.sqrt((1 / q).to_f)
    corr = o12.to_f / Math.sqrt(o11.to_f * o22.to_f)
    {
      dose: dose, rho: rho, states: n, pi2: pi2, p1: p1, a_star: a_star, da_star: da_star,
      c1: c1, dc1: dc1, O11: o11, O22: o22, O12: o12, D1: d1, D2: d2,
      c_A: c_a, c_C: c_c, c_joint: c_j, ratio: c_j / c_a, corr: corr
    }
  end

  def scan_laws(dose, steps: 200)
    rows = Array.new(steps) { |i| exact_t48(dose, Rational(i, steps)) }
    zero = rows[0]
    above = rows[1..]
    ratios = rows.map { |row| row[:ratio] }
    {
      dose: dose, steps: steps,
      c1_equals_a_star_at_zero: zero[:c1] == zero[:a_star],
      c1_below_a_star_above_zero: above.all? { |row| row[:c1] < row[:a_star] },
      dc1_negative_above_zero: above.all? { |row| row[:dc1] < 0 },
      min_gap_above_zero_decimal: above.map { |row| (row[:a_star] - row[:c1]).to_f }.min,
      ratio_decreasing: ratios.each_cons(2).all? { |a, b| b < a },
      ratio_at_zero: ratios[0], ratio_at_last: ratios[-1],
      linear_law_d1_ok: dose == 1 ? rows.all? { |row| row[:c1] == (2 - row[:rho]) / 5 } : nil
    }
  end
end
