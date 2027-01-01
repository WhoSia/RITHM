# frozen_string_literal: true

# RITHM-2.11 R66-T57 design constants: the T56 70-cell frame unchanged (seed
# 20261232), the five T57 arms (E14 interior-threshold shrinkage toward the
# pooled boundary t_pool, E15 pooled three-moment boundary t_pool3) and the
# recalibrated rho = 1/4 kill bound K3' referenced to the oracle rule E0.
require_relative 'r66_t56_design'

module R66T57Design
  SEED = R66T56Design::SEED
  PERIODS = R66T56Design::PERIODS
  M_REPS = R66T56Design::M_REPS
  LAMBDAS = [0.25, 0.5, 0.75, 1.0].freeze
  ARMS = (LAMBDAS.map { |l| "E14_#{l}" } + ['E15']).freeze
  RHO_STAR_H = R66T56Design.summary['rho_star_h']
  FRONTIER_RHOS = [0.25, 0.375, 0.5].freeze
  FRONTIER_N = [2000, 10_000, 20_000].freeze
  GAP_FRACTION = 0.15

  module_function

  def cell_list
    R66T56Design.cell_list
  end

  def true_cost_for(world, rho)
    R66T56Design.true_cost_for(world, rho)
  end

  def summary
    { 'lambdas' => LAMBDAS, 'arms' => ARMS, 'frame' => 'T56 70 cells', 'cells' => cell_list.length,
      'rho_star_h' => RHO_STAR_H, 'frontier_rhos' => FRONTIER_RHOS, 'frontier_n' => FRONTIER_N,
      'gap_fraction' => GAP_FRACTION, 'k3_reference' => 'E0 (oracle boundary on the same rho_hat)',
      'audit_file' => 'R66_T56_RESULTS.json' }
  end
end
