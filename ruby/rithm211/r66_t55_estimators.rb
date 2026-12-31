# frozen_string_literal: true

# RITHM-2.11 R66-T55 rho_hat-noise arms: the cell-level distribution-free
# variance inputs (rho_stats), the nine E10/E11 decisions on the T54 rows and
# their summaries (p_release, p_wrong, regret).
require_relative 'r66_t50_invert'
require_relative 'r66_t50_estimators'
require_relative 'r66_t52_anchor'
require_relative 'r66_t54_band'
require_relative 'r66_t55_shrink'
require_relative 'r66_t55_gate'
require_relative 'r66_t55_design'

module R66T55Estimators
  module_function

  def finite_rho(rows)
    rows.map { |r| r[2] }.select(&:finite?)
  end

  # Cell-level distribution-free variance inputs and the E10 shrinkage factors.
  def rho_stats(rows)
    xs = finite_rho(rows)
    d = xs.length
    sd = R66T55Shrink.sd(xs)
    v_emp = sd * sd
    mn, mx = xs.min, xs.max
    v_range = R66T55Shrink.range_variance(mn, mx)
    v_boot = R66T55Shrink.multiplier_variance_quantile(xs)
    s2 = xs.sum { |x| x * x }
    stable = d >= 100 && v_boot <= 4.0 * v_emp
    z_h = R66T55Shrink.hoeffding_radius(mx - mn, d)
    sk, ku = R66T55Shrink.shape(xs)
    { 'd' => d, 'mean' => R66T55Shrink.mean(xs), 'sd' => sd, 'min' => mn, 'max' => mx,
      'skew' => sk, 'exkurt' => ku, 's2' => s2, 'v_emp' => v_emp, 'v_boot' => v_boot,
      'v_range' => v_range, 'boot_ratio' => v_boot / v_emp,
      'c_emp' => R66T55Shrink.js_factor(d, v_emp, s2),
      'c_boot' => R66T55Shrink.js_factor(d, v_boot, s2),
      'c_df' => R66T55Shrink.js_factor(d, v_range, s2),
      'stable' => stable, 'fallback' => stable ? 0 : 1,
      's_used' => stable ? Math.sqrt(v_boot) : z_h, 'z_h' => z_h }
  end

  def summ(dec, right_release, miss)
    p_rel = dec.count(true).to_f / dec.length
    p_wrong = right_release ? 1.0 - p_rel : p_rel
    { 'p_release' => p_rel, 'p_wrong' => p_wrong, 'regret' => p_wrong * miss }
  end

  # One decision per arm per row; gate-closed rows keep the E2 decision.
  def arm_decisions(rows, st, reset_n)
    out = R66T55Design::ARMS.to_h { |a| [a, []] }
    rows.each do |m1, m2, x, u|
      e2 = R66T50Invert.invert_boundary(m1, m2, u)
      s = R66T54Band.s_hat(e2, reset_n)
      unless R66T55Gate.open?(s)
        d2 = R66T50Invert.release_from_law(e2[0], e2[1], x)
        R66T55Design::ARMS.each { |a| out[a] << d2 }
        next
      end
      qs, ws = R66T55Gate.e5_law(m1, m2, u)
      R66T55Design::ARMS.each do |a|
        out[a] << R66T50Invert.release_from_law(qs, ws, R66T55Gate.corrected_rho(a, x, st))
      end
    end
    out
  end

  # T55 cell fields: rho_stats plus the nine arm summaries.
  def analyze(rows, right_release, miss, reset_n)
    st = rho_stats(rows)
    dec = arm_decisions(rows, st, reset_n)
    arms = R66T55Design::ARMS.to_h { |a| [a.to_s, summ(dec[a], right_release, miss)] }
    { 'rho_stats' => st, 'arms' => arms }
  end
end
