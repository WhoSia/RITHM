# frozen_string_literal: true

# RITHM-2.11 R66-T57 per-cell analysis on the T56 frame: the threshold-bias
# diagnostics (bias57), the pooled three-moment boundary (pool3) and the five
# T57 arm summaries (p_release, p_wrong, regret).
require_relative 'r66_t56_rows'
require_relative 'r66_t56_pool'
require_relative 'r66_t56_estimators'
require_relative 'r66_t57_bias'
require_relative 'r66_t57_pool3'
require_relative 'r66_t57_gate'
require_relative 'r66_t57_design'

module R66T57Estimators
  module_function

  def arm_decisions(recs, t_pool, t_pool3)
    out = {}
    R66T57Design::LAMBDAS.each { |l| out["E14_#{l}"] = R66T57Gate.e14(recs, l, t_pool) }
    out['E15'] = R66T57Gate.e15(recs, t_pool3)
    out
  end

  def analyze(rows, right_release, miss, reset_n)
    recs = R66T56Rows.build(rows, reset_n)
    pool = R66T56Pool.fit(recs)
    p3 = R66T57Pool3.fit(recs)
    dec = arm_decisions(recs, pool['t_pool'], p3['t_pool3'])
    arms = dec.to_h { |a, d| [a, R66T56Estimators.summ(d, right_release, miss)] }
    { 'bias57' => R66T57Bias.stats(recs, right_release, pool['t_pool']),
      'pool3' => p3, 'arms_t57' => arms }
  end
end
