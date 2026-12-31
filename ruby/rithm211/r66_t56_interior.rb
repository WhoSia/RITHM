# frozen_string_literal: true

# RITHM-2.11 R66-T56 interior-threshold (t3) joint diagnostics on gate-open
# interior rows: SD of t3, Pearson correlations of x and m2 with t3 and the
# joint gap SD s_gap of t5 - rho_hat used by the E13 abstention band.
require_relative 'r66_t56_stats'

module R66T56Interior
  S = R66T56Stats

  module_function

  def stats(recs)
    i = recs.select { |r| r[:open] && r[:interior] && S.finite(r[:x]) && r[:t5] && r[:t3] }
    xs = i.map { |r| r[:x] }
    t3s = i.map { |r| r[:t3] }
    gaps = i.map { |r| r[:t5] - r[:x] }
    { 't3_rows' => i.length, 'sd_t3' => S.sd(t3s), 's_gap' => S.sd(gaps),
      'corr_x3' => S.corr(xs, t3s), 'corr_t3m2' => S.corr(t3s, i.map { |r| r[:m2] }) }
  end
end
