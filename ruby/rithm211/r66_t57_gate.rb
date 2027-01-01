# frozen_string_literal: true

# RITHM-2.11 R66-T57 arms on the T56 gate frame. E14_lambda shrinks the
# interior-law threshold t3 toward the pooled boundary t_pool on gate-open
# interior rows (release iff x < (1 - lambda) t3 + lambda t_pool); other
# gate-open rows keep the E3 decision d3. E15 releases iff x < t_pool3, the
# pooled three-moment boundary. Gate-closed rows keep E2 everywhere.
require_relative 'r66_t56_stats'

module R66T57Gate
  S = R66T56Stats

  module_function

  # E14: interior rows shrink t3 toward t_pool; every other open row keeps d3.
  def e14(recs, lambda, t_pool)
    recs.map do |r|
      next r[:d2] unless r[:open]
      next r[:d3] unless S.finite(r[:x]) && r[:t3] && S.finite(t_pool)
      r[:x] < (1.0 - lambda) * r[:t3] + lambda * t_pool
    end
  end

  # E15: gate-open rows compare x with the pooled three-moment boundary.
  def e15(recs, t_pool3)
    recs.map do |r|
      next r[:d2] unless r[:open]
      next r[:d5] unless S.finite(r[:x]) && S.finite(t_pool3)
      r[:x] < t_pool3
    end
  end
end
