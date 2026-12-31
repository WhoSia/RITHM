# frozen_string_literal: true

# RITHM-2.11 R66-T52 design constants (identical to T51) plus the frozen exact
# geometry of the anchored fits at the exact moments (2/5, 19/100): feasible
# u-ranges of E3/E4 and their exact-moment release regions in u at the H rho
# cells, companion to R66T51Design's E1/E2 table.
require_relative 'r66_t50_exact'
require_relative 'r66_t51_design'
require_relative 'r66_t52_anchor'
module R66T52Design
  SEED = R66T51Design::SEED
  PERIODS = R66T51Design::PERIODS
  RESET_BUDGETS = R66T51Design::RESET_BUDGETS
  M_REPS = R66T51Design::M_REPS
  RHO_CELLS = R66T51Design::RHO_CELLS
  EXACT_M = R66T51Design::EXACT_M
  SCAN_LOW = 1.5
  SCAN_HIGH = 12.0
  SCAN_STEP = 0.01
  module_function
  def exact_law(kind, u)
    m1, m2 = EXACT_M
    kind == :e3 ? R66T52Anchor.boundary_from_m1_u(m1, u) : R66T52Anchor.boundary_from_m2_u(m2, u)
  end
  def feasible_range(kind)
    lo = nil
    hi = nil
    steps = ((SCAN_HIGH - SCAN_LOW) / 0.001).round
    (0..steps).each do |i|
      u = SCAN_LOW + i * 0.001
      next if exact_law(kind, u).nil?
      lo ||= u
      hi = u
    end
    [lo, hi]
  end
  def law_at(kind, u)
    m1, m2 = EXACT_M
    case kind
    when :e3 then R66T52Anchor.invert_e3(m1, m2, u)
    when :e4 then R66T52Anchor.invert_e4(m1, m2, u)
    else R66T50Invert.invert_boundary(m1, m2, u)
    end
  end
  def release?(rho, u, kind)
    qs, ws = law_at(kind, u)
    c = R66T50Cost.full_cost_float(qs, ws, rho)
    c.finite? && c < R66T50Cost::BASELINE_F
  end
  def edge(a, b, rho, kind, rising)
    60.times do
      mid = (a + b) / 2.0
      if release?(rho, mid, kind) == rising then b = mid else a = mid end
    end
    (a + b) / 2.0
  end
  # Single release interval [lo, hi] in u at the exact moments (hi = nil: inf).
  def region(rho, kind)
    steps = ((SCAN_HIGH - SCAN_LOW) / SCAN_STEP).round
    grid = ->(i) { SCAN_LOW + i * SCAN_STEP }
    first = (0..steps).find { |i| release?(rho, grid.call(i), kind) }
    return nil if first.nil?
    lo = first.zero? ? grid.call(0) : edge(grid.call(first - 1), grid.call(first), rho, kind, true)
    last = first
    last += 1 while last < steps && release?(rho, grid.call(last + 1), kind)
    hi = last == steps ? nil : edge(grid.call(last), grid.call(last + 1), rho, kind, false)
    [lo, hi]
  end
  # Exact moments: E3/E4 return H (q2 = 1/2, w = 1/4) at u = 4.
  def anchored_summary
    out = { 'exact_law' => {}, 'feasible_u' => {}, 'regions' => {} }
    %i[e3 e4].each do |kind|
      law = exact_law(kind, 4.0)
      out['exact_law'][kind.to_s] = { 'q2' => law[0][1], 'w_on_s' => law[1][0],
                                      'projected' => law[2] }
      out['feasible_u'][kind.to_s] = feasible_range(kind)
      out['regions'][kind.to_s] = RHO_CELLS['H'].to_h { |rho| [rho.to_s, region(rho, kind)] }
    end
    out
  end
end
