# frozen_string_literal: true
require 'minitest/autorun'
require 'json'
require_relative 'r66_t50_exact'
require_relative 'r66_t50_invert'
require_relative 'r66_t52_anchor'
require_relative 'r66_t53_adaptive'
require_relative 'r66_t53_design'
class TestR66T53Adaptive < Minitest::Test
  H_LAW = [[0.1, 0.5], [0.25, 0.75]].freeze
  K_LAW = [[0.2, 0.55], [3.0 / 7, 4.0 / 7]].freeze
  def test_anchor_sd_and_gate_on_exact_laws
    [200, 2000, 20_000].each do |n|
      assert_in_delta Math.sqrt(18.0 / n), R66T53Adaptive.anchor_sd(H_LAW, n), 1e-12
      assert_in_delta Math.sqrt((2925.0 / 242) / n), R66T53Adaptive.anchor_sd(K_LAW, n), 1e-12
      assert_equal n >= 2000, R66T53Adaptive.gate_open?(H_LAW, n)
      assert_equal n >= 2000, R66T53Adaptive.gate_open?(K_LAW, n)
    end
    assert_in_delta 0.15, R66T53Adaptive::GATE_C, 1e-15
  end
  def test_gate_closed_returns_e2_exactly
    [[0.4, 0.19, 5.0], [0.4, 0.19, 3.9], [0.4, 0.19, 35.0 / 11], [0.4, 0.19, 7.5]].each do |m1, m2, u|
      e2 = R66T50Invert.invert_boundary(m1, m2, u)
      assert_equal e2, R66T53Adaptive.invert_e5(m1, m2, u, 200)
      assert_equal e2, R66T53Adaptive.invert_e6(m1, m2, u, 200)
    end
  end
  def test_e5_anchors_both_branches_when_gate_open
    proj = R66T53Adaptive.invert_e5(0.4, 0.19, 5.0, 2000)
    fit = R66T52Anchor.boundary_from_m1_u(0.4, 5.0)
    assert_equal [fit[0], fit[1], true], proj
    interior = R66T53Adaptive.invert_e5(0.4, 0.19, 3.9, 2000)
    fit2 = R66T52Anchor.boundary_from_m1_u(0.4, 3.9)
    assert_equal [fit2[0], fit2[1], true], interior
    refute_equal R66T52Anchor.invert_e3(0.4, 0.19, 3.9), interior
    assert_in_delta 0.4918032786885247, interior[0][1], 1e-12
    assert_in_delta 0.2343096234309625, interior[1][0], 1e-12
    k = R66T53Adaptive.invert_e5(0.4, 0.19, 35.0 / 11, 2000)
    assert k[2]
    assert_in_delta 0.44, k[0][1], 1e-12
    assert_in_delta 2.0 / 17, k[1][0], 1e-12
    refute R66T50Invert.release_from_law(k[0], k[1], 0.0)
    refute R66T50Invert.release_from_law(k[0], k[1], 0.5)
  end
  def test_e6_is_the_gated_t52_anchor
    [[0.4, 0.19, 5.0], [0.4, 0.19, 3.9], [0.4, 0.19, 35.0 / 11], [0.4, 0.19, 7.5]].each do |m1, m2, u|
      assert_equal R66T52Anchor.invert_e3(m1, m2, u), R66T53Adaptive.invert_e6(m1, m2, u, 2000)
    end
  end
  def test_exact_design_gate_and_regions
    s = R66T53Design.summary
    assert_in_delta 18.0, s['exact_sd_u']['H']['2000']**2 * 2000, 1e-9
    assert_in_delta 0.3, s['exact_sd_u']['H']['200'], 1e-12
    assert_in_delta 0.2458330415, s['exact_sd_u']['K']['200'], 1e-9
    assert_in_delta 0.5, s['exact_e5_law_h']['q2'], 1e-12
    assert_in_delta 0.3563377856, s['exact_e5_law_h']['threshold'], 1e-6
    assert_operator s['exact_e5_law_k']['cost_rho0'], :>, 1.65
    r = s['regions']
    assert_in_delta 3.5555854875, r['0.0'][0][0], 1e-6
    assert_nil r['0.0'][0][1]
    assert_in_delta 3.8442017887, r['0.25'][0][0], 1e-6
    assert_in_delta 4.2547692281, r['0.5'][0][0], 1e-6
    assert_in_delta 7.0, r['0.5'][0][1], 1e-9
    assert_in_delta 5.4377127882, r['0.9'][0][0], 1e-6
  end
  def test_saved_results_shape_and_t52_slice_identity
    path = File.join(__dir__, 'R66_T53_RESULTS.json')
    skip 'R66_T53_RESULTS.json not generated yet' unless File.file?(path)
    data = JSON.parse(File.read(path))
    assert_equal 36, data['cells'].length
    assert_equal [200, 2000, 20_000], data['design']['resets']
    assert_equal 0.15, data['design']['gate_c']
    assert(data['cells'].all? { |c| %w[E0 E1 E2 E3 E4 E5 E6 O1 O2 diag branch t53].all? { |k| c.key?(k) } })
    assert_equal 12, data['cells'].count { |c| c.key?('threshold') }
    t52 = JSON.parse(File.read(File.join(__dir__, 'R66_T52_RESULTS.json')))
    ref = t52['cells'].to_h { |c| [[c['world'], c['M'], c['rho'], c['n']], c] }
    data['cells'].each do |c|
      r = ref.fetch([c['world'], c['M'], c['rho'], c['n']])
      %w[world M rho n reps C_full_true C_full_decimal release_is_right rho_sd_sqrtM
         O3_E0_disagreements E0 E1 E2 O1 O2 E3 E4 branch].each { |k| assert_equal r[k], c[k], k }
      assert_equal r['threshold'], c['threshold'] if r.key?('threshold')
      if c['n'] == 200
        assert_equal 0, c['t53']['gate_open']
        assert_equal c['E2']['regret'], c['E5']['regret']
        assert_equal c['E2']['p_release'], c['E5']['p_release']
        assert_equal c['E2']['regret'], c['E6']['regret']
      end
    end
  end
end
