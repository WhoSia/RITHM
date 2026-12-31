# frozen_string_literal: true

# RITHM-2.11 R66-T55 design constants: the 60 inherited T54 cells plus the
# n = 10000 probe at M = 10000 (10 cells, 70 in total), the nine T55 arms,
# the bootstrap and Hoeffding constants and the T51/T54 exact summaries.
require_relative 'r66_t54_design'

module R66T55Design
  SEED = R66T54Design::SEED
  PERIODS = R66T54Design::PERIODS
  M_REPS = R66T54Design::M_REPS
  BASE_BUDGETS = R66T54Design::RESET_BUDGETS
  PROBE_BUDGET = 10_000
  RHO_CELLS = R66T54Design::RHO_CELLS
  ARMS = %i[E10_js_emp E10_js_boot E10_js_df E10_eb_emp E11_low_1 E11_low_2
            E11_high_1 E11_high_2 E11_hb].freeze
  KAPPAS = [1.0, 2.0].freeze
  BOOT_B = 1000
  BOOT_Q = 0.95
  BOOT_SEED = 20_261_255
  DELTA = 0.05

  module_function

  # The inherited T51 reset budgets, plus the T55 n = 10000 probe at M = 10000.
  def budgets_for(m_periods)
    m_periods == 10_000 ? BASE_BUDGETS + [PROBE_BUDGET] : BASE_BUDGETS
  end

  # [world, M, rho, n] for the 70 T55 cells.
  def cell_list
    RHO_CELLS.flat_map do |name, rhos|
      M_REPS.keys.flat_map do |m|
        rhos.flat_map { |rho| budgets_for(m).map { |n| [name, m, rho, n] } }
      end
    end
  end

  def true_cost_for(world, rho)
    R66T54Design.true_cost_for(world, rho)
  end

  def summary
    { 'probe_budget' => PROBE_BUDGET, 'probe_m' => 10_000, 'cells' => cell_list.length,
      'arms' => ARMS.map(&:to_s), 'kappas' => KAPPAS,
      'bootstrap' => { 'b' => BOOT_B, 'q' => BOOT_Q, 'seed' => BOOT_SEED },
      'hoeffding_delta' => DELTA, 'negative_control_world' => 'K' }
  end
end
