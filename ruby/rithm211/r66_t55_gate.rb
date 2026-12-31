# frozen_string_literal: true

# RITHM-2.11 R66-T55 gate decisions on the T53/T54 frame. Every T55 arm acts
# on gate-open rows only (T53 gate s_hat <= 0.15); gate-closed rows keep the
# T50 E2 decision, so the T53/T54 n = 200 gate defence is inherited. On
# gate-open rows the arm replaces rho_hat inside release_from_law on the T53
# E5 law L5 (boundary_from_m1_u(m1, u) when feasible, else the E2 law):
# E10 shrinks rho_hat toward rho0 = 0 (James-Stein c x, positive-part EB
# x max(0, 1 - v/x^2)); E11 shifts it by the bootstrap bound (low: x - kappa s,
# high: x + kappa s; hb: x - min(s, z_H)).
require_relative 'r66_t50_invert'
require_relative 'r66_t52_anchor'
require_relative 'r66_t54_gate'
require_relative 'r66_t55_shrink'

module R66T55Gate
  C_GATE = R66T54Gate::C_GATE

  module_function

  def open?(s)
    s <= C_GATE
  end

  # T53 E5 law: the (m1, u) anchored boundary law when feasible, else E2.
  def e5_law(m1, m2, u)
    fit = R66T52Anchor.boundary_from_m1_u(m1, u)
    return [fit[0], fit[1]] if fit
    e2 = R66T50Invert.invert_boundary(m1, m2, u)
    [e2[0], e2[1]]
  end

  # Corrected rho_hat of one T55 arm; st is the cell rho_stats hash.
  def corrected_rho(arm, x, st)
    return x unless x.finite?
    case arm
    when :E10_js_emp then st['c_emp'] * x
    when :E10_js_boot then st['c_boot'] * x
    when :E10_js_df then st['c_df'] * x
    when :E10_eb_emp then x * R66T55Shrink.eb_factor(x, st['v_emp'])
    when :E11_low_1 then x - 1.0 * st['s_used']
    when :E11_low_2 then x - 2.0 * st['s_used']
    when :E11_high_1 then x + 1.0 * st['s_used']
    when :E11_high_2 then x + 2.0 * st['s_used']
    when :E11_hb then x - [st['s_used'], st['z_h']].min
    else raise ArgumentError, "unknown T55 arm #{arm}"
    end
  end
end
