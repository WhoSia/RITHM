# frozen_string_literal: true

# RITHM-2.11 R66-T54 design constants: the continuous rho scan, the kappa grid
# of the three-zone band gate (symmetric and asymmetric), the E8 beta and E9
# tau grids, the calibrated c_n kappa set and the exact-moment cost table at
# the scan cells. T51/T53 frozen objects (seed, periods, reps, reset budgets,
# worlds, moments, baseline) are inherited unchanged.
require_relative 'r66_t50_exact'
require_relative 'r66_t50_estimators'
require_relative 'r66_t51_design'

module R66T54Design
  SEED = R66T51Design::SEED
  PERIODS = R66T51Design::PERIODS
  RESET_BUDGETS = R66T51Design::RESET_BUDGETS
  M_REPS = R66T51Design::M_REPS
  RHO_SCAN_H = [0.0, 0.125, 0.25, 0.375, 0.5, 0.75, 0.9, 1.0].freeze
  RHO_SCAN_K = [0.0, 0.5].freeze
  RHO_CELLS = { 'H' => RHO_SCAN_H, 'K' => RHO_SCAN_K }.freeze
  SYMMETRIC = [[0.0, 0.0], [0.5, 0.5], [1.0, 1.0], [1.5, 1.5], [2.0, 2.0], [3.0, 3.0],
               [5.0, 5.0]].freeze
  ASYMMETRIC = [[1.0, 0.0], [0.0, 1.0], [2.0, 0.0], [0.0, 2.0], [3.0, 1.0], [1.0, 3.0],
                [5.0, 1.0], [1.0, 5.0]].freeze
  KGRID = (SYMMETRIC + ASYMMETRIC).freeze
  BETAS = [0.0, 0.25, 0.5, 0.75, 1.0].freeze
  TAUS = [0.25, 0.5, 1.0, 1.5].freeze
  CN_KAPPAS = [1.0, 2.0, 3.0, 5.0].freeze

  module_function

  # At rho = 1 the z process is frozen, so the 3k-state stationary system is
  # singular: the limit cost is the w-mixture of the frozen-z stationary costs
  # (equals the rho -> 1- limit of exact_cost; H 1.82265625, K 1.834851...).
  def limit_cost(world)
    world.sum do |q, wt|
      wt * R66T50Exact.exact_cost([[q, Rational(1)]], Rational(1), Rational(1))
    end
  end

  def true_cost_for(world, rho)
    rho == 1.0 ? limit_cost(world) : R66T50Exact.exact_cost(world, Rational(1), Rational(rho.to_s))
  end

  # Exact full-release cost at rho (dose 1) for the scan cells, as floats.
  def exact_costs
    RHO_CELLS.to_h do |name, rhos|
      world = R66T50Exact::WORLDS[name]
      [name, rhos.to_h do |rho|
        c = true_cost_for(world, rho)
        [rho.to_s, { 'C_full_true' => c.to_s, 'decimal' => c.to_f,
                     'release_is_right' => c < R66T50Exact::BASELINE }]
      end]
    end
  end

  def summary
    { 'rho_scan' => RHO_CELLS, 'kgrid' => KGRID, 'betas' => BETAS, 'taus' => TAUS,
      'cn_kappas' => CN_KAPPAS, 'gate_c' => 0.15,
      'exact_threshold_h' => R66T50Estimators::RHO_STAR_H, 'exact' => exact_costs }
  end
end
