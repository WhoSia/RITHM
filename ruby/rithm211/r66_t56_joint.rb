# frozen_string_literal: true

# RITHM-2.11 R66-T56 joint (rho_hat, t5) noise diagnostics on the gate-open
# rows of one cell: SDs, Pearson correlations, the gap t5 - rho_hat and its
# variance ratio against the additive sd_x^2 + sd_t5^2.
require_relative 'r66_t56_stats'
require_relative 'r66_t56_rows'

module R66T56Joint
  S = R66T56Stats

  module_function

  # Anchor-threshold joint diagnostics on gate-open rows with finite x and t5.
  def stats(recs)
    g = recs.select { |r| r[:open] && S.finite(r[:x]) && r[:t5] }
    xs = g.map { |r| r[:x] }
    ts = g.map { |r| r[:t5] }
    gaps = g.map { |r| r[:t5] - r[:x] }
    sd_x = S.sd(xs)
    sd_t5 = S.sd(ts)
    gap_sd = S.sd(gaps)
    ratio = sd_x && sd_t5 && gap_sd && (sd_x * sd_x + sd_t5 * sd_t5).positive? ?
      gap_sd * gap_sd / (sd_x * sd_x + sd_t5 * sd_t5) : nil
    { 'open_rows' => recs.count { |r| r[:open] }, 't5_rows' => g.length,
      'sd_x' => sd_x, 'sd_t5' => sd_t5, 't5_mean' => g.empty? ? nil : S.mean(ts),
      'gap_sd' => gap_sd, 'var_ratio' => ratio,
      'corr_xt' => S.corr(xs, ts), 'corr_xm2' => S.corr(xs, g.map { |r| r[:m2] }),
      'corr_tm2' => S.corr(ts, g.map { |r| r[:m2] }),
      'corr_tu' => S.corr(ts, g.map { |r| r[:u] }),
      'corr_xu' => S.corr(xs, g.map { |r| r[:u] }) }
  end
end
