# frozen_string_literal: true

# RITHM-2.11 R66-T51 exploratory diagnostics: spread of the reset moment u_hat,
# the baseline-moment boundary threshold u_B(m1, m2) and the empirical
# reset-budget crossover n_cross = c_w / sigma_B^2 (reported, no verdict).
module R66T51Diagnostics
  S_F = 0.1

  module_function

  def mean(xs)
    xs.sum / xs.length
  end

  def sd(xs)
    m = mean(xs)
    Math.sqrt(xs.sum { |x| (x - m)**2 } / (xs.length - 1))
  end

  # u of the boundary law (q1 = s) fitted to (m1, m2); nil when it is infeasible.
  def boundary_u(m1, m2)
    return nil unless m1.finite? && m2.finite? && m1 > S_F
    q2 = (m2 - S_F * S_F) / (m1 - S_F) - S_F
    return nil unless q2 > S_F && q2 <= 1.0
    w = (q2 - m1) / (q2 - S_F)
    return nil unless w >= 0.0 && w <= 1.0
    w / S_F + (1.0 - w) / q2
  end

  # rows: per-replicate [m1_hat, m2_hat, rho_hat, u_hat].
  def summarize(rows, reset_n, var_coeff)
    us = rows.map { |r| r[3] }.select(&:finite?)
    ubs = []
    crossings = 0
    rows.each do |m1, m2, _rho, u|
      ub = boundary_u(m1, m2)
      next if ub.nil? || !u.finite?
      ubs << ub
      crossings += 1 if u > ub
    end
    sd_ub = ubs.length > 1 ? sd(ubs) : nil
    out = { 'u_mean' => mean(us), 'u_sd' => sd(us), 'u_sd_theory' => Math.sqrt(var_coeff / reset_n),
            'uB_mean' => ubs.empty? ? nil : mean(ubs),
            'uB_valid' => ubs.length.to_f / rows.length,
            'uB_sd' => sd_ub,
            'uB_crossing' => ubs.empty? ? nil : crossings.to_f / ubs.length }
    out['n_cross_emp'] = sd_ub && sd_ub > 0 ? var_coeff / (sd_ub * sd_ub) : nil
    out
  end
end
