# frozen_string_literal: true

# RITHM-2.11 R66-T50 two-point fiber inversions: T49 invert_float (E1), the T50
# boundary-consistent projection (E2), and the common release rule.
require_relative 'r66_t50_cost'

module R66T50Invert
  S_F = R66T50Cost::S_F
  BASELINE_F = R66T50Cost::BASELINE_F
  TOL = 1e-12

  module_function

  # Unconstrained two-point solution from (m1, m2, u); nil when the closed form fails.
  def unconstrained(m1, m2, u)
    den = u * m1 - 1.0
    return nil unless den.finite? && den > 0
    s_sum = (u * m2 - m1) / den
    prod = m1 * s_sum - m2
    disc = s_sum * s_sum - 4.0 * prod
    return nil if prod <= 0.0 || disc < 0.0
    r = Math.sqrt(disc)
    q1 = (s_sum - r) / 2.0
    q2 = (s_sum + r) / 2.0
    [q1, q2, q2 == q1 ? 0.0 : (q2 - m1) / (q2 - q1)]
  end

  def one_point(m1)
    [[R66T50Cost.clamp(m1, S_F, 1.0)], [1.0], true]
  end

  # T49 invert_float: clip the closed-form roots to [s, 1] and clip w to [0, 1].
  def invert_t49(m1, m2, u)
    sol = unconstrained(m1, m2, u)
    return one_point(m1) if sol.nil?
    q1, q2, = sol
    c1 = R66T50Cost.clamp(q1, S_F, 1.0)
    c2 = R66T50Cost.clamp(q2, S_F, 1.0)
    projected = (c1 != q1) || (c2 != q2)
    return [[c1], [1.0], true] if c2 - c1 <= TOL
    w = (c2 - m1) / (c2 - c1)
    if w < 0.0 || w > 1.0
      projected = true
      w = R66T50Cost.clamp(w, 0.0, 1.0)
    end
    [[c1, c2], [w, 1.0 - w], projected]
  end

  # T50 E2: feasible unconstrained solution unchanged; if q1 < s, set q1 = s and
  # re-solve (q2, w) from the two baseline moments; all other failures keep T49's rule.
  def invert_boundary(m1, m2, u)
    sol = unconstrained(m1, m2, u)
    if sol
      q1, q2, w = sol
      feasible = q1 >= S_F && q2 <= 1.0 && q2 - q1 > TOL && w >= 0.0 && w <= 1.0
      return [[q1, q2], [w, 1.0 - w], false] if feasible
      if q1 < S_F && m1 > S_F
        q2b = (m2 - S_F * S_F) / (m1 - S_F) - S_F
        if q2b > S_F && q2b <= 1.0
          wb = (q2b - m1) / (q2b - S_F)
          return [[S_F, q2b], [wb, 1.0 - wb], true] if wb >= 0.0 && wb <= 1.0
        end
      end
    end
    invert_t49(m1, m2, u)
  end

  def release_from_law(qs, ws, rho_hat)
    return false unless rho_hat.finite?
    rho = R66T50Cost.clamp(rho_hat, 0.0, 0.999)
    c = R66T50Cost.full_cost_float(qs, ws, rho)
    c.finite? && c < BASELINE_F
  end
end
