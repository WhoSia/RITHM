# frozen_string_literal: true

# RITHM-2.11 R66-T57 one-cell scorer: the T56 score path on the frozen 70-cell
# frame (same simulator, stream and inherited fields), merged with the T57
# threshold-bias diagnostics, pooled three-moment boundary and five arms.
require_relative 'r66_t56_cell'
require_relative 'r66_t57_estimators'

module R66T57Cell
  module_function

  def score(name, m_periods, rho, reset_n)
    world = R66T50Exact::WORLDS[name]
    rows = R66T56Cell.simulate(name, m_periods, rho, reset_n)
    true_cost = R66T57Design.true_cost_for(world, rho)
    miss = (true_cost - R66T50Exact::BASELINE).to_f.abs
    right = true_cost < R66T50Exact::BASELINE
    got = R66T50Estimators.decide(rows, name, world)
    cell = { 'world' => name, 'M' => m_periods, 'rho' => rho, 'n' => reset_n,
             'reps' => R66T57Design::M_REPS[m_periods], 'C_full_true' => true_cost.to_s,
             'C_full_decimal' => true_cost.to_f, 'release_is_right' => right,
             'rho_sd_sqrtM' => R66T55Study.rho_sd(rows) * Math.sqrt(m_periods),
             'O3_E0_disagreements' => got[:o3_disagree] }
    R66T55Study.inherited_fields(cell, rows, got, right, miss, name, m_periods, rho, reset_n)
    cell.merge!(R66T55Estimators.analyze(rows, right, miss, reset_n))
    cell.merge!(R66T56Estimators.analyze(rows, right, miss, reset_n))
    cell.merge!(R66T57Estimators.analyze(rows, right, miss, reset_n))
    cell
  end
end
