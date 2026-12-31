# frozen_string_literal: true

# RITHM-2.11 R66-T56 per-cell analysis: row records, joint (rho_hat, t5)
# diagnostics, the design-level pooled boundary, the four E12 and three E13
# arm summaries (p_release, p_wrong, regret) on the T55 frame.
require_relative 'r66_t56_design'
require_relative 'r66_t56_rows'
require_relative 'r66_t56_joint'
require_relative 'r66_t56_interior'
require_relative 'r66_t56_pool'
require_relative 'r66_t56_gate'

module R66T56Estimators
  module_function

  def summ(dec, right_release, miss)
    p_rel = dec.count(true).to_f / dec.length
    p_wrong = right_release ? 1.0 - p_rel : p_rel
    { 'p_release' => p_rel, 'p_wrong' => p_wrong, 'regret' => p_wrong * miss }
  end

  def arm_decisions(recs, t_pool, s_gap)
    out = {}
    R66T56Design::LAMBDAS.each { |l| out["E12_#{l}"] = R66T56Gate.e12(recs, l, t_pool) }
    R66T56Design::TAUS.each { |t| out["E13_#{t}"] = R66T56Gate.e13(recs, t, s_gap) }
    out
  end

  def analyze(rows, right_release, miss, reset_n)
    recs = R66T56Rows.build(rows, reset_n)
    joint = R66T56Joint.stats(recs).merge(R66T56Interior.stats(recs))
    pool = R66T56Pool.fit(recs)
    dec = arm_decisions(recs, pool['t_pool'], joint['s_gap'])
    arms = dec.to_h { |a, d| [a, summ(d, right_release, miss)] }
    { 'joint' => joint, 'pool' => pool, 'arms_t56' => arms }
  end
end
