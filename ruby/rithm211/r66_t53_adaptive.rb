# frozen_string_literal: true

# RITHM-2.11 R66-T53 adaptive boundary-priority anchor. E5 gates the reset
# anchor on an estimated SD of u_hat (from the row's own E2 law and the reset
# budget n): gate closed -> E2 unchanged; gate open -> the T52 (m1, u) anchored
# boundary law on every branch when feasible (projection and interior), else
# E2. E6 applies the same gate to the T52 anchor E3 (gated E3_n).
require_relative 'r66_t50_invert'
require_relative 'r66_t52_anchor'

module R66T53Adaptive
  S_F = R66T50Cost::S_F
  GATE_C = 0.15

  module_function

  # Plug-in SD of u_hat for a law (qs, ws) at reset budget n: each reset draws
  # q ~ w and two correlated Bernoulli(s/q) switches, so
  #   s_hat^2 = [ (mu - nu)/2 + max(nu - mu^2, 0) ] / (n s^2).
  def anchor_sd(law, n)
    qs, ws = law[0], law[1]
    mu = 0.0
    nu = 0.0
    qs.each_with_index do |q, i|
      p = S_F / q
      mu += ws[i] * p
      nu += ws[i] * p * p
    end
    var_p = nu - mu * mu
    var_p = 0.0 if var_p.negative?
    var_u = (0.5 * (mu - nu) + var_p) / (n * S_F * S_F)
    Math.sqrt(var_u.positive? ? var_u : 0.0)
  end

  # True when the estimated anchor SD is within the precision gate c = 0.15.
  def gate_open?(e2_law, n)
    anchor_sd(e2_law, n) <= GATE_C
  end

  # E5: gate closed -> E2 unchanged; gate open -> the T52 (m1, u) anchored
  # boundary law on every branch when feasible, else E2 unchanged.
  def invert_e5(m1, m2, u, reset_n)
    e2 = R66T50Invert.invert_boundary(m1, m2, u)
    return e2 unless gate_open?(e2, reset_n)
    fit = R66T52Anchor.boundary_from_m1_u(m1, u)
    fit.nil? ? e2 : [fit[0], fit[1], true]
  end

  # E6: the same gate applied to the T52 anchor E3 (gated E3_n).
  def invert_e6(m1, m2, u, reset_n)
    e2 = R66T50Invert.invert_boundary(m1, m2, u)
    return e2 unless gate_open?(e2, reset_n)
    R66T52Anchor.invert_e3(m1, m2, u)
  end
end
