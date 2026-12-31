# frozen_string_literal: true

# RITHM-2.11 R66-T52 anchored-estimator decisions (E3, E4) and per-cell branch
# diagnostics on the T51 rows: wrong decisions on the projection branch vs the
# rest, boundary-branch law-only errors at rho_true, anchor fallbacks, and the
# implied release threshold rho*(law) over boundary rows.
require_relative 'r66_t50_estimators'
require_relative 'r66_t52_anchor'
module R66T52Estimators
  LAW_RULES = { 'E1' => :e1, 'E2' => :e2, 'E3' => :e3, 'E4' => :e4 }.freeze
  THRESHOLD_ARMS = { 'E2' => :e2, 'E3' => :e3, 'E4' => :e4 }.freeze
  module_function
  def law_for(rule, m1, m2, u)
    case rule
    when :e1 then R66T50Invert.invert_t49(m1, m2, u)
    when :e2 then R66T50Invert.invert_boundary(m1, m2, u)
    when :e3 then R66T52Anchor.invert_e3(m1, m2, u)
    when :e4 then R66T52Anchor.invert_e4(m1, m2, u)
    end
  end
  # Returns { 'E3' => summary, 'E4' => summary, 'branch' => {...} } for one cell.
  # got is the R66T50Estimators.decide output for the same rows.
  def analyze(rows, got, right_release, miss, rho_true)
    decisions = got[:decisions]
    wrong_boundary = %w[E0 E1 E2 O1 O2 E3 E4].to_h { |a| [a, 0] }
    wrong_other = %w[E0 E1 E2 O1 O2 E3 E4].to_h { |a| [a, 0] }
    law_wrong = LAW_RULES.keys.to_h { |a| [a, 0] }
    boundary = 0
    fallback = { 'E3' => 0, 'E4' => 0 }
    e3d = []
    e3p = []
    e4d = []
    e4p = []
    rows.each_with_index do |(m1, m2, rho_hat, u), i|
      bnd = R66T52Anchor.projection_branch?(m1, m2, u)
      boundary += 1 if bnd
      l3 = R66T52Anchor.invert_e3(m1, m2, u)
      l4 = R66T52Anchor.invert_e4(m1, m2, u)
      d3 = R66T50Invert.release_from_law(l3[0], l3[1], rho_hat)
      d4 = R66T50Invert.release_from_law(l4[0], l4[1], rho_hat)
      e3d << d3
      e3p << l3[2]
      e4d << d4
      e4p << l4[2]
      decisions.each do |sym, arr|
        w = arr[i] != right_release
        (bnd ? wrong_boundary : wrong_other)[sym.to_s] += 1 if w
      end
      (bnd ? wrong_boundary : wrong_other)['E3'] += 1 if d3 != right_release
      (bnd ? wrong_boundary : wrong_other)['E4'] += 1 if d4 != right_release
      next unless bnd
      LAW_RULES.each do |arm, rule|
        qs, ws, = law_for(rule, m1, m2, u)
        law_wrong[arm] += 1 if R66T50Invert.release_from_law(qs, ws, rho_true) != right_release
      end
      fallback['E3'] += 1 if R66T52Anchor.boundary_from_m1_u(m1, u).nil?
      fallback['E4'] += 1 if R66T52Anchor.boundary_from_m2_u(m2, u).nil?
    end
    {
      'E3' => R66T50Estimators.summarize(e3d, e3p, right_release, miss),
      'E4' => R66T50Estimators.summarize(e4d, e4p, right_release, miss),
      'branch' => { 'boundary_rows' => boundary, 'anchor_fallback' => fallback,
                    'wrong_boundary' => wrong_boundary, 'wrong_other' => wrong_other,
                    'law_only_boundary_wrong' => law_wrong }
    }
  end
  def mean(xs)
    xs.sum / xs.length
  end
  def sd(xs)
    m = mean(xs)
    Math.sqrt(xs.sum { |x| (x - m)**2 } / (xs.length - 1))
  end
  # Mean and SD of the implied release threshold rho*(law) over boundary rows.
  def threshold_summary(rows)
    THRESHOLD_ARMS.to_h do |arm, rule|
      vals = []
      rows.each do |m1, m2, _rho, u|
        next unless R66T52Anchor.projection_branch?(m1, m2, u)
        qs, ws, = law_for(rule, m1, m2, u)
        t = R66T52Anchor.release_threshold([qs, ws])
        vals << t unless t.nil?
      end
      stat = vals.length > 1 ? { 'n' => vals.length, 'mean' => mean(vals), 'sd' => sd(vals) } :
                               { 'n' => vals.length, 'mean' => nil, 'sd' => nil }
      [arm, stat]
    end
  end
end
