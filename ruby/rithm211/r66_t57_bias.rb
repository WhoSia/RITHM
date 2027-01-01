# frozen_string_literal: true

# RITHM-2.11 R66-T57 threshold-bias measurement on the T56 row records: the
# level of the interior-law threshold t3 and the anchor threshold t5 against
# the oracle boundary rho*_H and the pooled boundary t_pool, and the E0/E3
# flip counts A (E0 wrong, E3 right) and B (E0 right, E3 wrong).
require_relative 'r66_t56_stats'
require_relative 'r66_t57_design'

module R66T57Bias
  S = R66T56Stats
  STAR = R66T57Design::RHO_STAR_H

  module_function

  def mean_or_nil(xs)
    xs.empty? ? nil : S.mean(xs)
  end

  def frac(xs, &pred)
    xs.empty? ? nil : xs.count(&pred).to_f / xs.length
  end

  def stats(recs, right, t_pool)
    open = recs.select { |r| r[:open] }
    t5 = open.map { |r| r[:t5] }.compact
    t3 = open.select { |r| r[:interior] && r[:t3] }.map { |r| r[:t3] }
    e0 = recs.map { |r| S.finite(r[:x]) && r[:x] < STAR }
    d3 = recs.map { |r| r[:d3] }
    a_idx = (0...recs.length).select { |i| e0[i] != right && d3[i] == right }
    b_idx = (0...recs.length).select { |i| e0[i] == right && d3[i] != right }
    m3 = mean_or_nil(t3)
    m5 = mean_or_nil(t5)
    { 't3_rows' => t3.length, 't5_rows' => t5.length,
      'mean_t3' => m3, 'b3' => m3 ? m3 - STAR : nil, 'sd_t3' => S.sd(t3),
      'mean_t5' => m5, 'b5' => m5 ? m5 - STAR : nil, 'sd_t5' => S.sd(t5),
      'frac_t3_above_star' => frac(t3) { |t| t > STAR },
      'frac_t5_above_star' => frac(t5) { |t| t > STAR },
      'frac_t3_above_pool' => S.finite(t_pool) ? frac(t3) { |t| t > t_pool } : nil,
      'flip_a' => a_idx.length, 'flip_b' => b_idx.length,
      'flip_net' => a_idx.length - b_idx.length,
      'flip_a_interior' => a_idx.count { |i| recs[i][:interior] },
      'flip_b_interior' => b_idx.count { |i| recs[i][:interior] },
      'e0_wrong' => e0.count { |d| d != right }, 'e3_wrong' => d3.count { |d| d != right } }
  end
end
