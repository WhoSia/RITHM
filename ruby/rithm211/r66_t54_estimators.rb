# frozen_string_literal: true
# RITHM-2.11 R66-T54 three-zone band gate (E7) and selection-aware rho_hat
# decisions (E8 shrink toward E3, E9 one-SE abstain-to-E3) with the T53 s_hat band.
require_relative 'r66_t50_estimators'
require_relative 'r66_t51_diagnostics'
require_relative 'r66_t52_anchor'
require_relative 'r66_t53_adaptive'
require_relative 'r66_t54_band'
require_relative 'r66_t54_gate'
require_relative 'r66_t54_design'

module R66T54Estimators
  module_function
  def summ(dec, right_release, miss, abstain = nil)
    p_rel = dec.count(true).to_f / dec.length
    p_wrong = right_release ? 1.0 - p_rel : p_rel
    out = { 'p_release' => p_rel, 'p_wrong' => p_wrong, 'regret' => p_wrong * miss }
    out['abstain'] = abstain unless abstain.nil?
    out
  end
  # One row: s_hat, band width w, reset-only SE, the three base decisions
  # (E2, E3, anchor) and the interior-branch thresholds t3 (E3), t5 (anchor).
  def row_record(m1, m2, rho_hat, u, n, d1, d2)
    e2 = R66T50Invert.invert_boundary(m1, m2, u)
    l3 = R66T52Anchor.invert_e3(m1, m2, u)
    a = R66T52Anchor.boundary_from_m1_u(m1, u)
    int = !R66T52Anchor.unconstrained_feasible(R66T50Invert.unconstrained(m1, m2, u)).nil?
    { s: R66T54Band.s_hat(e2, n), w: R66T54Band.lip_band(m1, m2, u, n, d1, d2)[2],
      se_reset: R66T54Band.reset_se(e2, n),
      d2: R66T50Invert.release_from_law(e2[0], e2[1], rho_hat),
      d3: R66T50Invert.release_from_law(l3[0], l3[1], rho_hat),
      da: R66T50Invert.release_from_law(*(a || e2)[0, 2], rho_hat),
      rh: rho_hat, interior: int,
      t5: (int && a) ? R66T52Anchor.release_threshold([a[0], a[1]]) : nil,
      t3: int ? R66T52Anchor.release_threshold([l3[0], l3[1]]) : nil }
  end
  # E7: three-zone gate on the banded s_hat (precise -> E5 law, abstain -> E3,
  # noisy -> E2) for each (kappa_low, kappa_high) in KGRID.
  def e7_arms(recs, right_release, miss)
    R66T54Design::KGRID.to_h do |kl, kh|
      zones = recs.map { |r| R66T54Gate.zone(r[:s], r[:w], kl, kh) }
      dec = zones.zip(recs).map { |z, r| z == :precise ? r[:da] : (z == :noisy ? r[:d2] : r[:d3]) }
      ["#{kl},#{kh}", summ(dec, right_release, miss, zones.count(:abstain))]
    end
  end
  # E8(beta): T53 gate open and interior row with t3, t5 -> release iff
  # rho_hat < t5 + beta (t3 - t5); every other row keeps the E5 law.
  def e8_arm(recs, beta, right_release, miss)
    dec = recs.map do |r|
      open = R66T54Gate.t53_open?(r[:s])
      if open && r[:interior] && r[:t3] && r[:t5] && r[:rh].finite?
        next r[:rh] < R66T54Gate.shrink_t(r[:t5], r[:t3], beta)
      end
      open ? r[:da] : r[:d2]
    end
    summ(dec, right_release, miss)
  end
  # E9(tau): T53 gate open and interior row with t5 -> abstain to the E3
  # decision when |rho_hat - t5| <= tau * s_rho (cell SD of rho_hat).
  def e9_arm(recs, tau, s_rho, right_release, miss)
    dec = recs.map do |r|
      open = R66T54Gate.t53_open?(r[:s])
      abst = open && r[:interior] && r[:t5] && r[:rh].finite? && s_rho &&
             R66T54Gate.one_se_abstain?(r[:rh], r[:t5], tau, s_rho)
      abst ? r[:d3] : (open ? r[:da] : r[:d2])
    end
    summ(dec, right_release, miss)
  end
  # T54 fields of one cell: band diagnostics, E7/E8/E9 grids and the fixed-c
  # versus calibrated c_n(s_hat) = c + kappa * normal_se gate comparison.
  def analyze(rows, right_release, miss, n)
    st = R66T51Diagnostics
    d1 = st.sd(rows.map { |r| r[0] })
    d2 = st.sd(rows.map { |r| r[1] })
    rh_f = rows.map { |r| r[2] }.select(&:finite?)
    s_rho = rh_f.length > 1 ? st.sd(rh_f) : nil
    recs = rows.map { |m1, m2, rh, u| row_record(m1, m2, rh, u, n, d1, d2) }
    ss = recs.map { |r| r[:s] }
    ws = recs.map { |r| r[:w] }
    s_sd = st.sd(ss)
    normal = st.mean(ss.map { |s| R66T54Band.normal_se(s, n) })
    reset = st.mean(recs.map { |r| r[:se_reset] })
    gap_w = recs.map { |r| (r[:s] - R66T54Gate::C_GATE).abs / r[:w] }.min
    band = { 's_mean' => st.mean(ss), 's_sd_emp' => s_sd, 'normal_se_mean' => normal,
             'se_reset_mean' => reset, 'w_lip_mean' => st.mean(ws), 'w_lip_max' => ws.max,
             'min_gap_over_w' => gap_w, 'd_m1' => d1, 'd_m2' => d2, 's_rho' => s_rho,
             'normal_ratio' => s_sd / normal, 'reset_ratio' => s_sd / reset,
             'lip_ratio' => st.mean(ws) / s_sd }
    e8 = R66T54Design::BETAS.to_h { |b| [b.to_s, e8_arm(recs, b, right_release, miss)] }
    e9 = R66T54Design::TAUS.to_h { |t| [t.to_s, e9_arm(recs, t, s_rho, right_release, miss)] }
    cn = R66T54Design::CN_KAPPAS.to_h do |k|
      [k.to_s, recs.count do |r|
        s = r[:s]
        (s <= R66T54Gate::C_GATE + k * R66T54Band.normal_se(s, n)) != s <= R66T54Gate::C_GATE
      end]
    end
    { 'band' => band, 'E7' => e7_arms(recs, right_release, miss), 'E8' => e8, 'E9' => e9,
      'cn_changed' => cn }
  end
end