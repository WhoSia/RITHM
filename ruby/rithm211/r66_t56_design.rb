# frozen_string_literal: true

# RITHM-2.11 R66-T56 design constants: the T55 70-cell frame (60 T54 cells plus
# the ten n = 10000 probe cells), the seven T56 arms (E12 threshold shrinkage
# toward the cell-level pooled boundary t_pool, E13 coupled-gap abstention to
# E3) and the gate / pool constants.
require_relative 'r66_t50_estimators'
require_relative 'r66_t54_gate'
require_relative 'r66_t55_design'
require_relative 'r66_t55_estimators'

module R66T56Design
  SEED = R66T55Design::SEED
  PERIODS = R66T55Design::PERIODS
  M_REPS = R66T55Design::M_REPS
  LAMBDAS = [0.25, 0.5, 0.75, 1.0].freeze
  TAUS = [0.25, 0.5, 1.0].freeze
  ARMS = (LAMBDAS.map { |l| "E12_#{l}" } + TAUS.map { |t| "E13_#{t}" }).freeze
  C_GATE = R66T54Gate::C_GATE

  module_function

  def cell_list
    R66T55Design.cell_list
  end

  def true_cost_for(world, rho)
    R66T55Design.true_cost_for(world, rho)
  end

  def summary
    { 'lambdas' => LAMBDAS, 'taus' => TAUS, 'arms' => ARMS, 'gate_c' => C_GATE,
      'frame' => 'T55 70 cells', 'cells' => cell_list.length,
      'rho_star_h' => R66T50Estimators::RHO_STAR_H }
  end
end
