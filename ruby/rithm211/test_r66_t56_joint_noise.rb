# frozen_string_literal: true
require 'minitest/autorun'
require 'json'
require_relative 'r66_t56_stats'
require_relative 'r66_t56_rows'
require_relative 'r66_t56_joint'
require_relative 'r66_t56_interior'
require_relative 'r66_t56_pool'
require_relative 'r66_t56_gate'
require_relative 'r66_t56_design'

class TestR66T56JointNoise < Minitest::Test
  ARMS = %w[E12_0.25 E12_0.5 E12_0.75 E12_1.0 E13_0.25 E13_0.5 E13_1.0].freeze
  T55_ARMS = %w[E10_js_emp E10_js_boot E10_js_df E10_eb_emp E11_low_1 E11_low_2
                E11_high_1 E11_high_2 E11_hb].freeze

  def test_stats_helpers
    assert_equal 1.0, R66T56Stats.sd([1.0, 2.0, 3.0])
    assert_nil R66T56Stats.sd([1.0])
    assert_in_delta 1.0, R66T56Stats.corr([1.0, 2.0, 3.0], [2.0, 4.0, 6.0]), 1e-15
    assert_nil R66T56Stats.corr([1.0, 2.0, 3.0], [1.0, 1.0, 1.0])
    assert R66T56Stats.finite(0.5)
    refute R66T56Stats.finite(Float::NAN)
    refute R66T56Stats.finite(nil)
  end

  def test_row_record_thresholds_at_exact_moments
    rec = R66T56Rows.record(0.4, 0.195, 0.3, 4.0, 2000)
    assert rec[:open]
    assert rec[:interior]
    assert_in_delta 0.35633779522776604, rec[:t5], 1e-9
    assert_in_delta 0.4257626079618931, rec[:t3], 1e-12
    assert rec[:d2]
    assert rec[:d3]
    assert rec[:d5]
    k = R66T56Rows.record(0.4, 0.19, 0.5, 35.0 / 11, 2000)
    assert_nil k[:t5]
    assert_nil k[:t3]
    refute k[:d2]
  end

  def test_pool_boundary_status_and_calibration
    recs = Array.new(3) { { open: true, m1: 0.4, u: 4.0 } }
    fit = R66T56Pool.fit(recs)
    assert_equal 'ok', fit['status']
    assert_in_delta 0.35633779522776604, fit['t_pool'], 1e-9
    assert_equal 'no_crossing', R66T56Pool.fit([{ open: true, m1: 0.4, u: 35.0 / 11 }])['status']
    assert_equal 'undefined', R66T56Pool.fit([{ open: false, m1: 0.4, u: 4.0 }])['status']
    assert_equal 'no_law', R66T56Pool.fit([{ open: true, m1: 0.05, u: 4.0 }])['status']
  end

  def test_e12_and_e13_decisions
    base = { open: true, interior: true, x: 0.35, t5: 0.34, t3: 0.40, d2: false, d3: true, d5: false }
    recs = [base, base.merge(open: false, d2: true), base.merge(x: Float::NAN),
            base.merge(interior: false, t3: nil), base.merge(x: 0.30)]
    assert_equal [true, true, false, true, true], R66T56Gate.e12(recs, 1.0, 0.36)
    assert_equal [false, true, false, false, true], R66T56Gate.e12(recs, 0.5, 0.36)
    assert_equal [false, true, false, false, false], R66T56Gate.e12(recs, 1.0, nil)
    assert_equal [true, true, false, false, true], R66T56Gate.e13(recs, 0.5, 0.10)
    assert_equal [true, true, false, false, false], R66T56Gate.e13(recs, 0.25, 0.10)
    assert_equal [false, true, false, false, false], R66T56Gate.e13(recs, 1.0, nil)
  end

  def test_saved_results_identity_and_shape
    data = JSON.parse(File.read(File.join(__dir__, 'R66_T56_RESULTS.json')))
    t55 = JSON.parse(File.read(File.join(__dir__, 'R66_T55_RESULTS.json')))
    assert_equal 70, data['cells'].length
    ref = t55['cells'].to_h { |c| [[c['world'], c['M'], c['rho'], c['n']], c] }
    data['cells'].each do |c|
      r = ref.fetch([c['world'], c['M'], c['rho'], c['n']])
      %w[world M rho n reps C_full_true C_full_decimal release_is_right rho_sd_sqrtM
         O3_E0_disagreements E0 E1 E2 O1 O2 E3 E4 E5 E6 diag branch t53 rho_stats arms].each do |k|
        assert_equal r[k], c[k], k
      end
      assert_equal ARMS, c['arms_t56'].keys
      assert c['joint'].key?('var_ratio')
      assert c['pool'].key?('status')
    end
  end

  def test_n200_defence_k_control_and_pool_status
    data = JSON.parse(File.read(File.join(__dir__, 'R66_T56_RESULTS.json')))
    n200 = data['cells'].select { |c| c['n'] == 200 }
    assert_equal 20, n200.length
    n200.each do |c|
      assert_equal 0, c['t53']['gate_open']
      assert_equal 'undefined', c['pool']['status']
      ARMS.each do |a|
        assert_in_delta c['E2']['p_release'], c['arms_t56'][a]['p_release'], 0.0
        assert_in_delta c['E2']['regret'], c['arms_t56'][a]['regret'], 0.0
      end
    end
    data['cells'].select { |c| c['world'] == 'K' && c['n'] >= 2000 }.each do |c|
      assert_equal 'no_crossing', c['pool']['status']
      ARMS.each do |a|
        assert_equal 0.0, c['arms_t56'][a]['p_release']
        assert_equal 0.0, c['arms_t56'][a]['regret']
      end
    end
    h = data['cells'].select { |c| c['world'] == 'H' && c['n'] >= 2000 }
    assert(h.all? { |c| c['pool']['status'] == 'ok' })
    assert(h.all? { |c| (c['pool']['t_pool'] - 0.3563377855762418).abs <= 0.02 })
  end

  def spearman(a, b)
    ra = ranks(a)
    rb = ranks(b)
    n = ra.length
    ma = ra.sum / n
    mb = rb.sum / n
    num = ra.zip(rb).sum { |x, y| (x - ma) * (y - mb) }
    num / Math.sqrt(ra.sum { |x| (x - ma)**2 } * rb.sum { |y| (y - mb)**2 })
  end

  def ranks(v)
    order = (0...v.length).sort_by { |i| v[i] }
    r = Array.new(v.length)
    i = 0
    while i < v.length
      j = i
      j += 1 while j + 1 < v.length && v[order[j + 1]] == v[order[i]]
      avg = (i + j) / 2.0 + 1.0
      (i..j).each { |k| r[order[k]] = avg }
      i = j + 1
    end
    r
  end

  def test_k4_recheck_anti_ranked_t55_arms
    t55 = JSON.parse(File.read(File.join(__dir__, 'R66_T55_RESULTS.json')))
    cells = t55['cells'].to_h { |c| [[c['world'], c['M'], c['rho'], c['n']], c] }
    [2000, 10_000, 20_000].each do |n|
      %w[0.5 0.375].each do |rho|
        a = T55_ARMS.map { |k| cells[['H', 10_000, 0.25, n]]['arms'][k]['regret'] }
        b = T55_ARMS.map { |k| cells[['H', 10_000, rho.to_f, n]]['arms'][k]['regret'] }
        assert_operator spearman(a, b), :<=, -0.7, "n=#{n} rho=#{rho}"
      end
    end
  end
end
