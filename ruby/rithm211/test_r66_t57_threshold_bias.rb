# frozen_string_literal: true
require 'minitest/autorun'
require 'json'
require_relative 'r66_t57_design'
require_relative 'r66_t57_bias'
require_relative 'r66_t57_pool3'
require_relative 'r66_t57_gate'
require_relative 'r66_t57_k3_audit'

class TestR66T57ThresholdBias < Minitest::Test
  ARM_LIST = %w[E14_0.25 E14_0.5 E14_0.75 E14_1.0 E15].freeze

  def load_results(name)
    JSON.parse(File.read(File.join(__dir__, name)))
  end

  def test_bias_stats_and_flip_identity
    recs = [{ open: true, interior: true, x: 0.30, t3: 0.40, t5: 0.36, d2: false, d3: true, d5: true },
            { open: true, interior: false, x: 0.40, t3: nil, t5: 0.36, d2: false, d3: false, d5: false },
            { open: false, interior: false, x: 0.50, t3: nil, t5: nil, d2: true, d3: true, d5: true }]
    st = R66T57Bias.stats(recs, true, 0.37)
    assert_equal 1, st['t3_rows']
    assert_equal 2, st['t5_rows']
    assert_in_delta 0.40 - R66T57Design::RHO_STAR_H, st['b3'], 1e-12
    assert_in_delta 0.36 - R66T57Design::RHO_STAR_H, st['b5'], 1e-12
    assert_equal 1.0, st['frac_t3_above_star']
    assert_equal 1.0, st['frac_t3_above_pool']
    assert_equal 1.0, st['frac_t5_above_star']
    assert_equal [1, 0, 1, 2, 1], [st['flip_a'], st['flip_b'], st['flip_net'], st['e0_wrong'], st['e3_wrong']]
    assert_equal st['flip_net'], st['e0_wrong'] - st['e3_wrong']
  end

  def test_pool3_and_gate_decisions
    assert_equal 'undefined', R66T57Pool3.fit([{ open: false, m1: 0.4, m2: 0.19, u: 4.0 }])['status']
    fit = R66T57Pool3.fit(Array.new(2) { { open: true, m1: 0.4, m2: 0.19, u: 4.0 } })
    assert_equal 'ok', fit['status']
    assert_in_delta 0.1, fit['q1'], 1e-12
    assert_in_delta 0.5, fit['q2'], 1e-12
    assert_in_delta 0.35633779522776604, fit['t_pool3'], 1e-9
    assert_equal 'no_crossing', R66T57Pool3.fit([{ open: true, m1: 0.4, m2: 0.19, u: 35.0 / 11 }])['status']
    base = { open: true, interior: true, x: 0.39, t3: 0.40, t5: 0.34, d2: false, d3: true, d5: false }
    recs = [base, base.merge(open: false, d2: true), base.merge(x: Float::NAN),
            base.merge(interior: false, t3: nil), base.merge(x: 0.30)]
    assert_equal [false, true, true, true, true], R66T57Gate.e14(recs, 0.5, 0.36)
    assert_equal [true, true, true, true, true], R66T57Gate.e14(recs, 0.0, 0.36)
    assert_equal [false, true, true, true, true], R66T57Gate.e14(recs, 1.0, 0.36)
    assert_equal [true, true, true, true, true], R66T57Gate.e14(recs, 1.0, nil)
    e15recs = [{ open: true, x: 0.35, d2: false, d5: false }, { open: true, x: 0.37, d2: false, d5: true },
               { open: true, x: Float::NAN, d2: false, d5: true }, { open: false, x: 0.10, d2: true, d5: false }]
    assert_equal [true, false, true, true], R66T57Gate.e15(e15recs, 0.36)
    assert_equal [false, true, true, true], R66T57Gate.e15(e15recs, nil)
  end

  def test_saved_results_identity_and_shape
    data = load_results('R66_T57_RESULTS.json')
    t56 = load_results('R66_T56_RESULTS.json')
    assert_equal 70, data['cells'].length
    ref = t56['cells'].to_h { |c| [[c['world'], c['M'], c['rho'], c['n']], c] }
    data['cells'].each do |c|
      r = ref.fetch([c['world'], c['M'], c['rho'], c['n']])
      %w[world M rho n reps C_full_true C_full_decimal release_is_right rho_sd_sqrtM
         O3_E0_disagreements E0 E1 E2 O1 O2 E3 E4 E5 E6 diag branch t53 rho_stats arms joint pool
         arms_t56].each { |k| assert_equal r[k], c[k], k }
      assert_equal r['threshold'], c['threshold'] if r.key?('threshold')
      assert_equal ARM_LIST, c['arms_t57'].keys
      assert c['bias57'].key?('b3')
      assert c['pool3'].key?('t_pool3')
    end
    audit = data['k3_audit']
    assert_equal false, audit['e0_passes_original_k3']
    assert_equal [], audit['survivors_original']
    assert_equal %w[E12_0.75 E12_1.0], audit['survivors_recalibrated']
  end

