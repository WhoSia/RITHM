# frozen_string_literal: true

# RITHM-2.11 R66-T52 reset-anchored boundary fits on the projection branch:
# E3 fits the boundary law q1 = s from (m1, u), E4 from (m2, u). Every other
# case (feasible interior solution, failed anchor, no unconstrained solution)
# is exactly the T50 E2 boundary projection and T49 rule.
require_relative 'r66_t50_invert'
module R66T52Anchor
  S_F = R66T50Cost::S_F
  TOL = R66T50Invert::TOL
  module_function

  # Boundary law q1 = s from (m1, u): q2 = (m1 - s)/(1 - s u) and a = weight
  # on q2 = (m1 - s)/(q2 - s); nil unless 1 - s u > 0, s < q2 <= 1, 0 <= a <= 1.
  # Returns [[s, 1 - a], [q2, a], true].
  def boundary_from_m1_u(m1, u)
    return nil unless m1.finite? && u.finite?
    den = 1.0 - S_F * u
    return nil unless den > 0.0
    q2 = (m1 - S_F) / den
    return nil unless q2 > S_F && q2 <= 1.0
    a = (m1 - S_F) / (q2 - S_F)
    return nil unless a >= 0.0 && a <= 1.0
    [[S_F, q2], [1.0 - a, a], true]
  end
  # Boundary law q1 = s from (m2, u): x = (m2 - s^2)/(1 - s u),
  # q2 = (-s + sqrt(s^2 + 4 x))/2 and a = (m2 - s^2)/((q2 - s)(q2 + s)).
  # Returns [[s, 1 - a], [q2, a], true] under the same feasibility tests.
  def boundary_from_m2_u(m2, u)
    return nil unless m2.finite? && u.finite?
    den = 1.0 - S_F * u
    return nil unless den > 0.0
    x = (m2 - S_F * S_F) / den
    return nil unless x > 0.0
    q2 = (-S_F + Math.sqrt(S_F * S_F + 4.0 * x)) / 2.0
    return nil unless q2 > S_F && q2 <= 1.0
    a = (m2 - S_F * S_F) / ((q2 - S_F) * (q2 + S_F))
    return nil unless a >= 0.0 && a <= 1.0
    [[S_F, q2], [1.0 - a, a], true]
  end
  # T50 E2 boundary branch from (m1, m2), identical to invert_boundary.
  def boundary_from_m1_m2(m1, m2)
    q2 = (m2 - S_F * S_F) / (m1 - S_F) - S_F
    return nil unless q2 > S_F && q2 <= 1.0
    w = (q2 - m1) / (q2 - S_F)
    return nil unless w >= 0.0 && w <= 1.0
    [[S_F, q2], [w, 1.0 - w], true]
  end
  # E2's feasible interior solution or nil (same test as T50 invert_boundary).
  def unconstrained_feasible(sol)
    return nil if sol.nil?
    q1, q2, w = sol
    return nil unless q1 >= S_F && q2 <= 1.0 && q2 - q1 > TOL && w >= 0.0 && w <= 1.0
    [[q1, q2], [w, 1.0 - w], false]
  end
  # anchor :m1u (E3) or :m2u (E4); nil reproduces E2.
  def anchored(m1, m2, u, anchor)
    sol = R66T50Invert.unconstrained(m1, m2, u)
    unless sol.nil?
      interior = unconstrained_feasible(sol)
      return interior if interior
      if sol[0] < S_F && m1 > S_F
        fit = anchor == :m1u ? boundary_from_m1_u(m1, u) : (anchor == :m2u ? boundary_from_m2_u(m2, u) : nil)
        fit ||= boundary_from_m1_m2(m1, m2)
        return fit unless fit.nil?
      end
    end
    R66T50Invert.invert_t49(m1, m2, u)
  end
  def invert_e3(m1, m2, u)
    anchored(m1, m2, u, :m1u)
  end
  def invert_e4(m1, m2, u)
    anchored(m1, m2, u, :m2u)
  end
  # The projection branch for a row: unconstrained solution with q1 < s, m1 > s.
  def projection_branch?(m1, m2, u)
    sol = R66T50Invert.unconstrained(m1, m2, u)
    !sol.nil? && sol[0] < S_F && m1 > S_F
  end
  # Implied release threshold rho* in (0, 0.999): the crossing where
  # C_full(rho; law) - 33/20 rises through zero (24-step bisection); nil when
  # the cost is not below the baseline at 0 and above it at 0.999.
  def release_threshold(law)
    qs, ws = law
    lo = 0.0
    hi = 0.999
    flo = R66T50Cost.full_cost_float(qs, ws, lo) - R66T50Cost::BASELINE_F
    fhi = R66T50Cost.full_cost_float(qs, ws, hi) - R66T50Cost::BASELINE_F
    return nil unless flo.finite? && fhi.finite? && flo < 0.0 && fhi > 0.0
    24.times do
      mid = (lo + hi) / 2.0
      fm = R66T50Cost.full_cost_float(qs, ws, mid) - R66T50Cost::BASELINE_F
      hi = mid if fm > 0.0
      lo = mid unless fm > 0.0
    end
    (lo + hi) / 2.0
  end
end
