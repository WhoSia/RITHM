# frozen_string_literal: true

# RITHM-2.11 R66-T46 exact summary in native Ruby: the 60-step rational bracket
# of rho* (C_full = baseline), the 1000-grid secant slope bound and the
# exact_summary hash that reproduces R66_T46_RESULTS.json["exact"] field for
# field. The Python module r66_t46_finite_persistence.py remains the registered
# receipt source.
require_relative 'r66_t46_exact'

module R66T46Bounds
  E = R66T46Exact

  module_function

  # Exact rational bracket of the unique rho in (0, 1/2) with C_full = baseline.
  def rho_star_bracket(steps = 60)
    lo = Rational(0)
    hi = Rational(1, 2)
    steps.times do
      mid = (lo + hi) / 2
      if E.stationary_cost(E::WORLD_H, 1, mid) < E::BASELINE
        lo = mid
      else
        hi = mid
      end
    end
    [lo, hi]
  end

  # Max secant slope of C_full on the rho = i/grid grid in [0, 1 - 1/grid].
  def grid_slope_bound(grid = 1000)
    prev = E.stationary_cost(E::WORLD_H, 1, Rational(0))
    best = Rational(0)
    (1...grid).each do |i|
      cur = E.stationary_cost(E::WORLD_H, 1, Rational(i, grid))
      step = (cur - prev) * grid
      best = step if step > best
      prev = cur
    end
    best
  end

  def exact_summary
    lo, hi = rho_star_bracket
    points = [Rational(0), Rational(1, 4), Rational(1, 2), Rational(9, 10), Rational(99, 100)]
    costs = points.to_h do |p|
      c = E.stationary_cost(E::WORLD_H, 1, p)
      [E.rat(p), { 'exact' => E.rat(c), 'decimal' => c.to_f }]
    end
    slope = grid_slope_bound
    { 'baseline_exact' => E.rat(E::BASELINE), 'full_release_cost' => costs,
      'rho_star_bracket' => { 'lo_exact' => E.rat(lo), 'hi_exact' => E.rat(hi),
                              'lo_decimal' => lo.to_f, 'hi_decimal' => hi.to_f,
                              'rho_star_decimal' => lo.to_f },
      'grid_slope_bound' => { 'grid' => 1000, 'max_secant_exact' => E.rat(slope),
                              'decimal' => slope.to_f } }
  end
end
