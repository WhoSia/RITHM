# frozen_string_literal: true

# RITHM-2.11 R66-T53 adaptive-anchor decisions (E5, E6) and per-cell diagnostics
# on the T52 rows: gate-open rows, anchor-feasible rows, interior-anchored rows
# (E5 anchor where E3 keeps the interior law) and the boundary-branch vs other-
# branch wrong split of E2/E3/E5.
require_relative 'r66_t50_estimators'
require_relative 'r66_t53_adaptive'

module R66T53Estimators
  ARMS = %w[E2 E3 E5].freeze

  module_function

  # rows: per-replicate [m1_hat, m2_hat, rho_hat, u_hat]. Returns
  # { 'E5' => summary, 'E6' => summary, 't53' => diagnostics }.
  def analyze(rows, right_release, miss, n)
    e5d = []
    e5p = []
    e6d = []
    e6p = []
    wrong_b = ARMS.to_h { |a| [a, 0] }
    wrong_o = ARMS.to_h { |a| [a, 0] }
    gate_open = 0
    anchor_ok = 0
    interior = 0
    rows.each do |m1, m2, rho_hat, u|
      e2 = R66T50Invert.invert_boundary(m1, m2, u)
      open = R66T53Adaptive.gate_open?(e2, n)
      gate_open += 1 if open
      l3 = R66T52Anchor.invert_e3(m1, m2, u)
      l5 = R66T53Adaptive.invert_e5(m1, m2, u, n)
      l6 = R66T53Adaptive.invert_e6(m1, m2, u, n)
      d2 = R66T50Invert.release_from_law(e2[0], e2[1], rho_hat)
      d3 = R66T50Invert.release_from_law(l3[0], l3[1], rho_hat)
      d5 = R66T50Invert.release_from_law(l5[0], l5[1], rho_hat)
      d6 = R66T50Invert.release_from_law(l6[0], l6[1], rho_hat)
      e5d << d5
      e5p << l5[2]
      e6d << d6
      e6p << l6[2]
      anchor_ok += 1 if open && !R66T52Anchor.boundary_from_m1_u(m1, u).nil?
      interior += 1 if open && l5[2] && e2[2] == false
      w = R66T52Anchor.projection_branch?(m1, m2, u) ? wrong_b : wrong_o
      w['E2'] += 1 if d2 != right_release
      w['E3'] += 1 if d3 != right_release
      w['E5'] += 1 if d5 != right_release
    end
    {
      'E5' => R66T50Estimators.summarize(e5d, e5p, right_release, miss),
      'E6' => R66T50Estimators.summarize(e6d, e6p, right_release, miss),
      't53' => { 'gate_open' => gate_open, 'anchor_feasible' => anchor_ok,
                 'interior_anchored' => interior, 'wrong_boundary' => wrong_b,
                 'wrong_other' => wrong_o }
    }
  end
end
