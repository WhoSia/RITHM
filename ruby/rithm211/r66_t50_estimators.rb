# frozen_string_literal: true

# RITHM-2.11 R66-T50 estimator decisions for one cell (E0, E1, E2, O1, O2, O3).
require_relative 'r66_t50_invert'

module R66T50Estimators
  RHO_STAR_H = 0.3563377855762418
  TRUE_M = [0.4, 0.19].freeze
  TRUE_U = { 'H' => 4.0, 'K' => 35.0 / 11 }.freeze

  module_function

  # rows: per-replicate [m1_hat, m2_hat, rho_hat, u_hat]. Returns
  # { decisions: {E0..O2 => [bool]}, projected: {E1,E2,O1,O2 => [bool]}, o3_disagree: Integer }.
  def decide(rows, name, world)
    qs_t = world.map { |q, _| q.to_f }
    ws_t = world.map { |_, w| w.to_f }
    dec = Hash.new { |h, k| h[k] = [] }
    proj = Hash.new { |h, k| h[k] = [] }
    o3_disagree = 0
    rows.each do |m1, m2, rho_hat, u_hat|
      e0 = rho_hat.finite? && rho_hat < RHO_STAR_H
      dec[:E0] << e0
      add(dec, proj, :E1, R66T50Invert.invert_t49(m1, m2, u_hat), rho_hat)
      add(dec, proj, :E2, R66T50Invert.invert_boundary(m1, m2, u_hat), rho_hat)
      add(dec, proj, :O1, R66T50Invert.invert_t49(TRUE_M[0], TRUE_M[1], u_hat), rho_hat)
      add(dec, proj, :O2, R66T50Invert.invert_t49(m1, m2, TRUE_U[name]), rho_hat)
      o3 = R66T50Invert.release_from_law(qs_t, ws_t, rho_hat)
      o3_disagree += 1 if o3 != e0
    end
    { decisions: dec, projected: proj, o3_disagree: o3_disagree }
  end

  def add(dec, proj, key, law, rho_hat)
    qs, ws, projected = law
    dec[key] << R66T50Invert.release_from_law(qs, ws, rho_hat)
    proj[key] << projected
  end

  def summarize(release, projected, right_release, miss)
    n = release.length
    p_rel = release.count(true).to_f / n
    p_wrong = right_release ? 1.0 - p_rel : p_rel
    { 'p_release' => p_rel, 'p_wrong' => p_wrong, 'regret' => p_wrong * miss,
      'projected' => projected.count(true).to_f / n }
  end
end
