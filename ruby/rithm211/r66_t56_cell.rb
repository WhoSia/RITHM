# frozen_string_literal: true

# RITHM-2.11 R66-T56 one-cell scorer: simulate the cell on the T55 stream
# (T51 kernel or the pure-Ruby T50 simulator), build the inherited T50-T55
# cell fields and merge the T56 joint diagnostics, pooled boundary and arms.
require_relative 'r66_t50_exact'
require_relative 'r66_t50_estimators'
require_relative 'r66_t50_sim'
require_relative 'r66_t51_kernel'
require_relative 'r66_t55_study'
require_relative 'r66_t56_design'
require_relative 'r66_t56_estimators'

module R66T56Cell
  module_function

  def simulate(name, m_periods, rho, reset_n)
    args = { world: R66T50Exact::WORLDS[name], groups: m_periods / R66T56Design::PERIODS,
             periods: R66T56Design::PERIODS, rho: rho, reps: R66T56Design::M_REPS[m_periods],
             reset_n: reset_n, seed: R66T56Design::SEED }
    R66T51Kernel.simulate_cell(**args) || R66T50Sim.simulate_cell(**args)
  end

  def score(name, m_periods, rho, reset_n)
    world = R66T50Exact::WORLDS[name]
    rows = simulate(name, m_periods, rho, reset_n)
    true_cost = R66T56Design.true_cost_for(world, rho)
    miss = (true_cost - R66T50Exact::BASELINE).to_f.abs
    right = true_cost < R66T50Exact::BASELINE
    got = R66T50Estimators.decide(rows, name, world)
    cell = { 'world' => name, 'M' => m_periods, 'rho' => rho, 'n' => reset_n,
             'reps' => R66T56Design::M_REPS[m_periods], 'C_full_true' => true_cost.to_s,
             'C_full_decimal' => true_cost.to_f, 'release_is_right' => right,
             'rho_sd_sqrtM' => R66T55Study.rho_sd(rows) * Math.sqrt(m_periods),
             'O3_E0_disagreements' => got[:o3_disagree] }
    R66T55Study.inherited_fields(cell, rows, got, right, miss, name, m_periods, rho, reset_n)
    cell.merge!(R66T55Estimators.analyze(rows, right, miss, reset_n))
    cell.merge!(R66T56Estimators.analyze(rows, right, miss, reset_n))
    cell
  end
end
