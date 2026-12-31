# frozen_string_literal: true

# RITHM-2.11 R66-T51 reset-budget sweep design: exact reset-budget variance
# coefficients, exact-moment release regions in u and single-threshold crossovers.
require_relative 'r66_t50_exact'
require_relative 'r66_t50_invert'

module R66T51Design
  SEED = 20_261_232
  PERIODS = 40
  RESET_BUDGETS = [200, 2000, 20_000].freeze
  M_REPS = { 2000 => 600, 10_000 => 300 }.freeze
  RHO_CELLS = { 'H' => [0.0, 0.25, 0.5, 0.9], 'K' => [0.0, 0.5] }.freeze
  TRUE_U = { 'H' => 4.0, 'K' => 35.0 / 11 }.freeze
  VAR_COEFF = { 'H' => 18.0, 'K' => 2925.0 / 242 }.freeze
  EXACT_M = [0.4, 0.19].freeze
  SCAN_LOW = 1.5
  SCAN_HIGH = 6.0
  SCAN_STEP = 0.001

  module_function

  def reset_sd(name, reset_n)
    Math.sqrt(VAR_COEFF.fetch(name) / reset_n)
  end

  def release?(rho, u, rule)
    m1, m2 = EXACT_M
    qs, ws, = rule == :e2 ? R66T50Invert.invert_boundary(m1, m2, u) :
                            R66T50Invert.invert_t49(m1, m2, u)
    R66T50Cost.full_cost_float(qs, ws, rho) < R66T50Cost::BASELINE_F
  end

  def edge_in(a, b, rho, rule)
    60.times do
      mid = (a + b) / 2.0
      release?(rho, mid, rule) ? b = mid : a = mid
    end
    (a + b) / 2.0
  end

  def edge_out(a, b, rho, rule)
    60.times do
      mid = (a + b) / 2.0
      release?(rho, mid, rule) ? a = mid : b = mid
    end
    (a + b) / 2.0
  end

  # Single release interval [lo, hi] in u at exact moments (hi = nil: infinity).
  def release_region(rho, rule)
    steps = ((SCAN_HIGH - SCAN_LOW) / SCAN_STEP).round
    grid = ->(i) { SCAN_LOW + i * SCAN_STEP }
    first = (0..steps).find { |i| release?(rho, grid.call(i), rule) }
    return nil if first.nil?
    lo = first.zero? ? grid.call(0) : edge_in(grid.call(first - 1), grid.call(first), rho, rule)
    last = first
    last += 1 while last < steps && release?(rho, grid.call(last + 1), rule)
    hi = last == steps ? nil : edge_out(grid.call(last), grid.call(last + 1), rho, rule)
    [lo, hi]
  end

  def gap_and_crossover(name, rho)
    region = release_region(rho, :e1)
    e2 = release_region(rho, :e2)
    if region.nil?
      return { 'region_e1' => nil, 'region_e2' => e2, 'gap' => nil, 'n_star' => nil }
    end
    u_true = TRUE_U.fetch(name)
    gaps = []
    gaps << (region[0] - u_true).abs
    gaps << (region[1] - u_true).abs unless region[1].nil?
    gap = gaps.min
    {
      'region_e1' => region, 'region_e2' => e2, 'u_true' => u_true, 'gap' => gap,
      'n_star' => gap > 0 ? VAR_COEFF.fetch(name) / (gap * gap) : nil,
      'sd_over_gap' => RESET_BUDGETS.to_h { |n| [n.to_s, reset_sd(name, n) / gap] }
    }
  end

  def exact_summary
    out = { 'reset_var_coeff' => VAR_COEFF, 'reset_sd' => {}, 'crossovers' => {} }
    RHO_CELLS.each do |name, rhos|
      out['reset_sd'][name] = RESET_BUDGETS.to_h { |n| [n.to_s, reset_sd(name, n)] }
      out['crossovers'][name] = rhos.to_h { |rho| [rho.to_s, gap_and_crossover(name, rho)] }
    end
    out
  end
end
