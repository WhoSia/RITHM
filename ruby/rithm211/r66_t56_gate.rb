# frozen_string_literal: true

# RITHM-2.11 R66-T56 arms on the T53/T54/T55 gate frame. E12_lambda shrinks
# the per-row anchor threshold t5 toward the design-level pooled boundary
# t_pool; E13_tau abstains to E3 when the anchor gap |t5 - x| is within tau
# cell SDs of the joint gap t5 - x on the gate-open interior rows. Gate-closed
# rows keep the E2 decision everywhere.
require_relative 'r66_t56_stats'

module R66T56Gate
  S = R66T56Stats

  module_function

  # E12: release iff x < (1 - lambda) t5 + lambda t_pool.
  def e12(recs, lambda, t_pool)
    recs.map do |r|
      next r[:d2] unless r[:open]
      next r[:d5] unless S.finite(r[:x]) && r[:t5] && S.finite(t_pool)
      r[:x] < (1.0 - lambda) * r[:t5] + lambda * t_pool
    end
  end

  # E13: abstain to d3 inside the gap band tau * s_gap.
  def e13(recs, tau, s_gap)
    recs.map do |r|
      next r[:d2] unless r[:open]
      ok = S.finite(r[:x]) && r[:t5] && r[:t3] && r[:interior] && S.finite(s_gap)
      next r[:d5] unless ok
      (r[:t5] - r[:x]).abs <= tau * s_gap ? r[:d3] : r[:d5]
    end
  end
end
