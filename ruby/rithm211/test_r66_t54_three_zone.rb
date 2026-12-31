# frozen_string_literal: true
require 'minitest/autorun'
require 'json'
require_relative 'r66_t50_exact'
require_relative 'r66_t50_invert'
require_relative 'r66_t52_anchor'
require_relative 'r66_t53_adaptive'
require_relative 'r66_t54_band'
require_relative 'r66_t54_gate'
require_relative 'r66_t54_design'
require_relative 'r66_t54_estimators'
class TestR66T54ThreeZone < Minitest::Test
  H_LAW = [[0.1, 0.5], [0.25, 0.75]].freeze
  def test_band_closed_forms_on_exact_h_law
    [200, 2000, 20_000].each do |n|
      assert_in_delta Math.sqrt(18.0 / n), R66T54Band.s_hat(H_LAW, n), 1e-12
      assert_in_delta 1.5 / n, R66T54Band.reset_se(H_LAW, n), 1e-12
      assert_in_delta Math.sqrt(18.0 / n) / Math.sqrt(2.0 * (n - 1)),
                        R66T54Band.normal_se(R66T54Band.s_hat(H_LAW, n), n), 1e-15
    end
    assert_in_delta Math.sqrt(18.0 / 2000), R66T53Adaptive.anchor_sd(H_LAW, 2000), 1e-15
  end
  def test_reset_se_matches_numeric_fourth_moment
    law = [[0.2, 0.55], [3.0 / 7, 4.0 / 7]]
    n = 2000
    ex = 0.0
    m = []
    law[0].each_with_index do |q, i|
      p = 0.1 / q
      [[0, (1 - p)**2], [1, 2 * p * (1 - p)], [2, p * p]].each do |k, pr|
        x = k / 0.2
        ex += law[1][i] * pr * x
        m << [x, law[1][i] * pr]
      end
    end
    var = m.sum { |x, pr| pr * x * x } - ex * ex
    m4 = m.sum { |x, pr| pr * (x - ex)**4 }
    expect = Math.sqrt((m4 - var * var) / n) / (2.0 * Math.sqrt(var) * Math.sqrt(n))
    assert_in_delta expect, R66T54Band.reset_se(law, n), 1e-12
  end
  def test_lip_band_contains_s_hat_and_is_ordered
    [[0.4, 0.19, 4.0, 2000, 0.0052, 0.0074], [0.4, 0.19, 3.9, 2000, 0.0052, 0.0074],
     [0.4, 0.19, 4.0, 200, 0.0103, 0.0148], [0.4, 0.19, 35.0 / 11, 20_000, 0.005, 0.007]].each do |m1, m2, u, n, d1, d2|
      lo, hi, w, s = R66T54Band.lip_band(m1, m2, u, n, d1, d2)
      assert_operator lo, :<=, s
      assert_operator s, :<=, hi
      assert_in_delta 0.5 * (hi - lo), w, 1e-15
      e2 = R66T50Invert.invert_boundary(m1, m2, u)
      assert_in_delta R66T54Band.s_hat(e2, n), s, 1e-15
    end
  end
  def test_gate_zones_and_thresholds
    assert_equal :precise, R66T54Gate.zone(0.09, 0.002, 0.0, 0.0)
    assert_equal :precise, R66T54Gate.zone(0.09, 0.002, 5.0, 5.0)
    assert_equal :abstain, R66T54Gate.zone(0.14, 0.02, 1.0, 1.0)
    assert_equal :noisy, R66T54Gate.zone(0.3, 0.01, 1.0, 1.0)
    assert_equal :noisy, R66T54Gate.zone(0.3, 0.1, 0.0, 0.0)
    assert R66T54Gate.t53_open?(0.15)
    refute R66T54Gate.t53_open?(0.150001)
    assert_in_delta 0.375, R66T54Gate.shrink_t(0.34, 0.44, 0.35), 1e-12
    assert R66T54Gate.one_se_abstain?(0.33, 0.34, 1.0, 0.02)
    refute R66T54Gate.one_se_abstain?(0.30, 0.34, 1.0, 0.02)
  end
  def test_e8_and_e9_endpoints_on_synthetic_rows
    recs = [{ s: 0.09, w: 0.01, se_reset: 0.001, d2: false, d3: true, da: false,
              rh: 0.30, interior: true, t5: 0.33, t3: 0.45 },
            { s: 0.09, w: 0.01, se_reset: 0.001, d2: true, d3: false, da: false,
              rh: 0.37, interior: true, t5: 0.33, t3: 0.45 }]
    assert_equal false, R66T54Estimators.e8_arm(recs, 0.0, true, 1.0)['p_release'].zero?
    assert_in_delta 0.5, R66T54Estimators.e8_arm(recs, 0.0, true, 1.0)['p_release'], 1e-15
    assert_in_delta 1.0, R66T54Estimators.e8_arm(recs, 1.0, true, 1.0)['p_release'], 1e-15
    assert_in_delta 0.5, R66T54Estimators.e9_arm(recs, 1.0, 0.05, true, 1.0)['p_release'], 1e-15
    assert_in_delta 0.0, R66T54Estimators.e9_arm(recs, 0.01, 0.05, true, 1.0)['p_release'], 1e-15
  end
  def test_saved_results_shape_and_t53_slice_identity
    path = File.join(__dir__, 'R66_T54_RESULTS.json')
    skip 'R66_T54_RESULTS.json not generated yet' unless File.file?(path)
    data = JSON.parse(File.read(path))
    assert_equal 60, data['cells'].length
    assert_equal 15, R66T54Design::KGRID.length
    assert(data['cells'].all? { |c| %w[band E7 E8 E9 cn_changed].all? { |k| c.key?(k) } })
    assert(data['cells'].all? { |c| c['E7'].length == 15 && c['E8'].length == 5 && c['E9'].length == 4 })
    assert_equal 6, data['cells'].count { |c| c['rho'] == 1.0 }
    t53 = JSON.parse(File.read(File.join(__dir__, 'R66_T53_RESULTS.json')))
    ref = t53['cells'].to_h { |c| [[c['world'], c['M'], c['rho'], c['n']], c] }
    data['cells'].each do |c|
      key = [c['world'], c['M'], c['rho'], c['n']]
      next unless ref.key?(key)
      r = ref.fetch(key)
      %w[world M rho n reps C_full_true C_full_decimal release_is_right rho_sd_sqrtM
         O3_E0_disagreements E0 E1 E2 O1 O2 E3 E4 E5 E6 branch].each { |k| assert_equal r[k], c[k], k }
      assert_equal r['threshold'], c['threshold'] if r.key?('threshold')
      assert_equal r['diag'], c['diag']
      assert_equal r['t53'], c['t53']
    end
    assert_in_delta 1.82265625, data['exact']['three_zone']['exact']['H']['1.0']['decimal'], 1e-12
  end
end
