# frozen_string_literal: true

# RITHM-2.11 R66-T53 design constants: precision-gate threshold c = 0.15, the
# plug-in anchor SD of the exact world laws at the T51 reset budgets, the exact
# K anchored law and the exact-moment E5 release regions in u at H.
require_relative 'r66_t50_exact'
require_relative 'r66_t50_invert'
require_relative 'r66_t50_cost'
require_relative 'r66_t51_design'
require_relative 'r66_t52_anchor'
require_relative 'r66_t53_adaptive'

module R66T53Design
  SEED = R66T51Design::SEED
  PERIODS = R66T51Design::PERIODS
  RESET_BUDGETS = R66T51Design::RESET_BUDGETS
  M_REPS = R66T51Design::M_REPS
  RHO_CELLS = R66T51Design::RHO_CELLS
  EXACT_M = R66T51Design::EXACT_M
  GATE_C = R66T53Adaptive::GATE_C
  SCAN_LOW = 1.5
  SCAN_HIGH = 12.0
  SCAN_STEP = 0.001

  module_function

  def exact_law(name)
    w = R66T50Exact::WORLDS.fetch(name)
    [w.map { |q, _| q.to_f }, w.map { |_, wt| wt.to_f }]
  end

  def e5_exact_law(u)
    fit = R66T52Anchor.boundary_from_m1_u(EXACT_M[0], u)
    return [fit[0], fit[1]] if fit
    law = R66T50Invert.invert_boundary(EXACT_M[0], EXACT_M[1], u)
    [law[0], law[1]]
  end

  def e5_release?(rho, u)
    qs, ws = e5_exact_law(u)
    c = R66T50Cost.full_cost_float(qs, ws, rho)
    c.finite? && c < R66T50Cost::BASELINE_F
  end

  def edge(rho, a, b, rising)
    50.times do
      mid = (a + b) / 2.0
      if e5_release?(rho, mid) == rising then b = mid else a = mid end
    end
    (a + b) / 2.0
  end

  # All release intervals [lo, hi] (hi = nil: inf) of the exact-moment E5 law.
  def regions(rho)
    steps = ((SCAN_HIGH - SCAN_LOW) / SCAN_STEP).round
    out = []
    start = nil
    (0..steps).each do |i|
      u = SCAN_LOW + i * SCAN_STEP
      rel = e5_release?(rho, u)
      if rel && start.nil?
        start = i.zero? ? u : edge(rho, u - SCAN_STEP, u, true)
      elsif !rel && !start.nil?
        out << [start, edge(rho, u - SCAN_STEP, u, false)]
        start = nil
      end
    end
    out << [start, nil] unless start.nil?
    out
  end

  def summary
    {
      'gate_c' => GATE_C,
      'exact_sd_u' => %w[H K].to_h do |name|
        [name, RESET_BUDGETS.to_h { |n| [n.to_s, R66T53Adaptive.anchor_sd(exact_law(name), n)] }]
      end,
      'exact_e5_law_h' => { 'q2' => 0.5, 'w_on_s' => 0.25,
                            'threshold' => R66T52Anchor.release_threshold([[0.1, 0.5], [0.25, 0.75]]) },
      'exact_e5_law_k' => { 'q2' => 0.44, 'w_on_s' => 2.0 / 17, 'a' => 15.0 / 17,
                            'cost_rho0' => R66T50Cost.full_cost_float([0.1, 0.44], [2.0 / 17, 15.0 / 17], 0.0) },
      'regions' => RHO_CELLS['H'].to_h { |rho| [rho.to_s, regions(rho)] }
    }
  end
end
