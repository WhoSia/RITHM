# frozen_string_literal: true

# RITHM-2.11 R66-T56 per-row records on the T53/T54/T55 frame: the T53 gate,
# the E2/E3/E5 decisions and the row thresholds t5 (L5, the T53 E5 law:
# (m1, u) anchor when feasible, else the E2 law) and t3 (T53 E3 law on
# interior rows). Thresholds are nil when the row is gate-closed or T52 fails
# to bracket a crossing.
require_relative 'r66_t50_invert'
require_relative 'r66_t52_anchor'
require_relative 'r66_t54_band'
require_relative 'r66_t54_gate'

module R66T56Rows
  module_function

  # T52 release threshold of a law as a finite Float, or nil.
  def threshold(law)
    t = R66T52Anchor.release_threshold(law)
    t.is_a?(Float) && t.finite? ? t : nil
  end

  def record(m1, m2, x, u, reset_n)
    e2 = R66T50Invert.invert_boundary(m1, m2, u)
    open = R66T54Gate.t53_open?(R66T54Band.s_hat(e2, reset_n))
    l3 = R66T52Anchor.invert_e3(m1, m2, u)
    a = R66T52Anchor.boundary_from_m1_u(m1, u)
    l5 = a ? [a[0], a[1]] : [e2[0], e2[1]]
    interior = !R66T52Anchor.unconstrained_feasible(R66T50Invert.unconstrained(m1, m2, u)).nil?
    { m1: m1, m2: m2, x: x, u: u, open: open, interior: interior, l5: l5,
      d2: R66T50Invert.release_from_law(e2[0], e2[1], x),
      d3: R66T50Invert.release_from_law(l3[0], l3[1], x),
      d5: R66T50Invert.release_from_law(l5[0], l5[1], x),
      t5: open ? threshold(l5) : nil,
      t3: open && interior ? threshold([l3[0], l3[1]]) : nil }
  end

  def build(rows, reset_n)
    rows.map { |m1, m2, x, u| record(m1, m2, x, u, reset_n) }
  end
end
