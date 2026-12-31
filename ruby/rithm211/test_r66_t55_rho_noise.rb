# frozen_string_literal: true
require 'minitest/autorun'
require 'json'
require_relative 'r66_t50_exact'
require_relative 'r66_t50_invert'
require_relative 'r66_t52_anchor'
require_relative 'r66_t55_shrink'
require_relative 'r66_t55_gate'
require_relative 'r66_t55_design'
require_relative 'r66_t55_estimators'

class TestR66T55RhoNoise < Minitest::Test
  ARMS = %w[E10_js_emp E10_js_boot E10_js_df E10_eb_emp E11_low_1 E11_low_2
            E11_high_1 E11_high_2 E11_hb].freeze

  def test_shrink_factors_and_bounds
    assert_in_delta 1.0 - 298 * 0.006 / 18.0, R66T55Shrink.js_factor(300, 0.006, 18.0), 1e-15
    assert_equal 0.0, R66T55Shrink.js_factor(2, 0.006, 18.0)
    assert_equal 0.0, R66T55Shrink.js_factor(10, 1.0, 1.0)
    assert_in_delta 1.0, R66T55Shrink.range_variance(0.0, 2.0), 1e-15
    assert_in_delta ((0.5 / 2.0)**2), R66T55Shrink.range_variance(-0.25, 0.25), 1e-15
    assert_in_delta Math.sqrt(Math.log(40.0) / 16.0), R66T55Shrink.hoeffding_radius(1.0, 8), 1e-15
    assert_in_delta 0.9, R66T55Shrink.eb_factor(0.25, 0.00625), 1e-15
    assert_equal 0.0, R66T55Shrink.eb_factor(0.05, 0.006)
    assert_equal 0.0, R66T55Shrink.eb_factor(0.0, 0.006)
    assert_equal 0.0, R66T55Shrink.eb_factor(Float::NAN, 0.006)
    sk, ku = R66T55Shrink.shape([-1.0, 1.0])
    assert_in_delta 0.0, sk, 1e-15
    assert_in_delta(-2.0, ku, 1e-15)
  end

  def test_multiplier_bootstrap_is_deterministic_and_bounded
    xs = [0.1, 0.2, 0.25, 0.3, 0.4, 0.5, 0.2, 0.15]
    a = R66T55Shrink.multiplier_variance_quantile(xs)
    b = R66T55Shrink.multiplier_variance_quantile(xs)
    assert_in_delta a, b, 0.0
    assert_operator a, :>, 0.0
    assert_operator a, :<=, R66T55Shrink.range_variance(xs.min, xs.max)
    assert_in_delta 0.0, R66T55Shrink.multiplier_variance_quantile([0.3] * 6), 1e-15
  end

  def test_gate_law_and_corrected_rho
    assert R66T55Gate.open?(0.15)
    refute R66T55Gate.open?(0.150001)
    qs, ws = R66T55Gate.e5_law(0.4, 0.19, 4.0)
    assert_in_delta 0.1, qs[0], 1e-12
    assert_in_delta 0.5, qs[1], 1e-12
    assert_in_delta 0.25, ws[0], 1e-12
    st = { 'c_emp' => 0.9, 'c_boot' => 0.8, 'c_df' => 0.5, 'v_emp' => 0.006, 's_used' => 0.08,
           'z_h' => 0.04 }
    assert_in_delta 0.36, R66T55Gate.corrected_rho(:E10_js_emp, 0.4, st), 1e-15
    assert_in_delta 0.32, R66T55Gate.corrected_rho(:E10_js_boot, 0.4, st), 1e-15
    assert_in_delta 0.20, R66T55Gate.corrected_rho(:E10_js_df, 0.4, st), 1e-15
    assert_in_delta 0.4 * (1.0 - 0.006 / 0.16), R66T55Gate.corrected_rho(:E10_eb_emp, 0.4, st), 1e-15
    assert_in_delta 0.32, R66T55Gate.corrected_rho(:E11_low_1, 0.4, st), 1e-15
    assert_in_delta 0.24, R66T55Gate.corrected_rho(:E11_low_2, 0.4, st), 1e-15
    assert_in_delta 0.48, R66T55Gate.corrected_rho(:E11_high_1, 0.4, st), 1e-15
    assert_in_delta 0.56, R66T55Gate.corrected_rho(:E11_high_2, 0.4, st), 1e-15
    assert_in_delta 0.36, R66T55Gate.corrected_rho(:E11_hb, 0.4, st), 1e-15
    assert R66T55Gate.corrected_rho(:E10_js_emp, Float::NAN, st).nan?
  end

  def test_saved_results_shape_and_t54_slice_identity
    data = JSON.parse(File.read(File.join(__dir__, 'R66_T55_RESULTS.json')))
    assert_equal 70, data['cells'].length
    assert_equal 10, data['cells'].count { |c| c['n'] == 10_000 }
    assert(data['cells'].select { |c| c['n'] == 10_000 }.all? { |c| c['M'] == 10_000 })
    assert(data['cells'].all? { |c| c['arms'].keys == ARMS && c['rho_stats'].key?('c_emp') })
    t54 = JSON.parse(File.read(File.join(__dir__, 'R66_T54_RESULTS.json')))
    ref = t54['cells'].to_h { |c| [[c['world'], c['M'], c['rho'], c['n']], c] }
    data['cells'].each do |c|
      r = ref[[c['world'], c['M'], c['rho'], c['n']]]
      next if r.nil?
      %w[E0 E1 E2 O1 O2 E3 E4 E5 E6].each { |k| assert_equal r[k], c[k], k }
      assert_equal r['t53'], c['t53']
    end
  end

  def test_n200_defence_and_k_cells
    data = JSON.parse(File.read(File.join(__dir__, 'R66_T55_RESULTS.json')))
    n200 = data['cells'].select { |c| c['n'] == 200 }
    assert_equal 20, n200.length
    n200.each do |c|
      assert_equal 0, c['t53']['gate_open']
      ARMS.each do |a|
        assert_in_delta c['E2']['p_release'], c['arms'][a]['p_release'], 0.0
        assert_in_delta c['E2']['regret'], c['arms'][a]['regret'], 0.0
      end
    end
    data['cells'].select { |c| c['world'] == 'K' && c['n'] >= 2000 }.each do |c|
      ARMS.each do |a|
        assert_equal 0.0, c['arms'][a]['p_release']
        assert_equal 0.0, c['arms'][a]['regret']
      end
    end
  end
end
