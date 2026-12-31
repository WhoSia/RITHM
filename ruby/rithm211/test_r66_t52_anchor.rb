# frozen_string_literal: true
require 'minitest/autorun'
require 'json'
require_relative 'r66_t50_exact'
require_relative 'r66_t50_invert'
require_relative 'r66_t52_anchor'
require_relative 'r66_t52_design'
require_relative 'r66_t52_estimators'
class TestR66T52Anchor < Minitest::Test
  def test_anchored_fits_recover_h_at_the_exact_moments
    [R66T52Anchor.boundary_from_m1_u(0.4, 4.0), R66T52Anchor.boundary_from_m2_u(0.19, 4.0)].each do |qs, ws, pr|
      assert pr
      assert_in_delta 0.1, qs[0], 1e-12
      assert_in_delta 0.5, qs[1], 1e-12
      assert_in_delta 0.25, ws[0], 1e-12
      assert_in_delta 0.75, ws[1], 1e-12
    end
  end
  def test_anchor_feasibility_edges_at_exact_moments
    assert R66T52Anchor.boundary_from_m1_u(0.4, 6.999)
    assert_nil R66T52Anchor.boundary_from_m1_u(0.4, 7.001)
    assert_nil R66T52Anchor.boundary_from_m1_u(0.4, 2.4)
    assert R66T52Anchor.boundary_from_m1_u(0.4, 2.6)
    assert R66T52Anchor.boundary_from_m2_u(0.19, 2.3)
    assert_nil R66T52Anchor.boundary_from_m2_u(0.19, 2.2)
    assert R66T52Anchor.boundary_from_m2_u(0.19, 8.36)
    assert_nil R66T52Anchor.boundary_from_m2_u(0.19, 8.37)
  end
  def test_e3_and_e4_replace_only_the_projected_branch
    e2 = R66T50Invert.invert_boundary(0.4, 0.19, 35.0 / 11)
    assert_equal e2, R66T52Anchor.invert_e3(0.4, 0.19, 35.0 / 11)
    assert_equal e2, R66T52Anchor.invert_e4(0.4, 0.19, 35.0 / 11)
    e2_bd = R66T50Invert.invert_boundary(0.4, 0.19, 5.0)
    assert_in_delta 0.1, e2_bd[0][0], 1e-12
    assert_in_delta 0.5, e2_bd[0][1], 1e-12
    e3 = R66T52Anchor.invert_e3(0.4, 0.19, 5.0)
    assert_in_delta 0.6, e3[0][1], 1e-12
    assert_in_delta 0.4, e3[1][0], 1e-12
    e4 = R66T52Anchor.invert_e4(0.4, 0.19, 5.0)
    assert_in_delta 0.5520797289396148, e4[0][1], 1e-12
    assert_in_delta 0.38940003986182137, e4[1][0], 1e-12
  end
  def test_fallbacks_equal_e2
    assert_equal R66T50Invert.invert_boundary(0.4, 0.19, 7.5), R66T52Anchor.invert_e3(0.4, 0.19, 7.5)
    assert_equal R66T50Invert.invert_boundary(0.4, 0.19, 9.0), R66T52Anchor.invert_e4(0.4, 0.19, 9.0)
    assert_equal R66T50Invert.invert_t49(0.4, 0.19, 0.5), R66T52Anchor.invert_e3(0.4, 0.19, 0.5)
    assert_equal R66T50Invert.invert_t49(0.4, 0.19, 0.5), R66T52Anchor.invert_e4(0.4, 0.19, 0.5)
    assert_equal R66T50Invert.invert_t49(0.4, 0.19, Float::NAN),
                 R66T52Anchor.invert_e3(0.4, 0.19, Float::NAN)
  end
  def test_projection_branch_and_threshold
    assert R66T52Anchor.projection_branch?(0.4, 0.19, 5.0)
    refute R66T52Anchor.projection_branch?(0.4, 0.19, 35.0 / 11)
    refute R66T52Anchor.projection_branch?(0.4, 0.19, 3.9)
    t = R66T52Anchor.release_threshold([[0.1, 0.5], [0.25, 0.75]])
    assert_in_delta 0.3563377855762418, t, 1e-5
    th = R66T52Estimators.threshold_summary([[0.4, 0.19, 0.25, 5.0], [0.4, 0.19, 0.25, 5.0]])
    assert_equal 2, th['E3']['n']
    assert_in_delta 0.7863158049881458, th['E3']['mean'], 1e-5
  end
  def test_exact_moment_release_regions_with_anchor_bands
    s = R66T52Design.anchored_summary
    assert_in_delta 0.5, s['exact_law']['e3']['q2'], 1e-12
    assert_in_delta 0.25, s['exact_law']['e4']['w_on_s'], 1e-12
    r = s['regions']
    assert_in_delta 3.7190599625, r['e3']['0.25'][0], 1e-6
    assert_nil r['e3']['0.25'][1]
    assert_in_delta 4.2547692281, r['e3']['0.5'][0], 1e-6
    assert_in_delta 7.0, r['e3']['0.5'][1], 1e-9
    assert_in_delta 4.2267125199, r['e4']['0.5'][0], 1e-6
    assert_in_delta 8.3636363636, r['e4']['0.5'][1], 1e-6
    assert_in_delta 5.4377127882, r['e3']['0.9'][0], 1e-6
  end
  def test_saved_results_shape_and_t51_slice_identity
    path = File.join(__dir__, 'R66_T52_RESULTS.json')
    skip 'R66_T52_RESULTS.json not generated yet' unless File.file?(path)
    data = JSON.parse(File.read(path))
    assert_equal 36, data['cells'].length
    assert_equal [200, 2000, 20_000], data['design']['resets']
    assert(data['cells'].all? { |c| %w[E0 E1 E2 E3 E4 O1 O2 diag branch].all? { |k| c.key?(k) } })
    assert_equal 12, data['cells'].count { |c| c.key?('threshold') }
    t51 = JSON.parse(File.read(File.join(__dir__, 'R66_T51_RESULTS.json')))
    ref = t51['cells'].to_h { |c| [[c['world'], c['M'], c['rho'], c['n']], c] }
    data['cells'].each do |c|
      r = ref.fetch([c['world'], c['M'], c['rho'], c['n']])
      %w[rho_sd_sqrtM O3_E0_disagreements].each { |k| assert_equal r[k], c[k], k }
      %w[E0 E1 E2 O1 O2].each do |k|
        %w[p_release p_wrong regret projected].each do |f|
          assert_equal r[k][f], c[k][f], "#{c['world']} #{c['M']} #{c['rho']} #{c['n']} #{k}.#{f}"
        end
      end
      assert_equal r['diag'], c['diag']
    end
  end
end
