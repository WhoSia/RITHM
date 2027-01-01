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

  def test_gate_defence_control_and_invariants
    data = load_results('R66_T57_RESULTS.json')
    n200 = data['cells'].select { |c| c['n'] == 200 }
    assert_equal 20, n200.length
    n200.each do |c|
      assert_equal 'undefined', c['pool3']['status']
      ARM_LIST.each do |a|
        assert_in_delta c['E2']['p_release'], c['arms_t57'][a]['p_release'], 0.0
        assert_in_delta c['E2']['regret'], c['arms_t57'][a]['regret'], 0.0
      end
    end
    k = data['cells'].select { |c| c['world'] == 'K' && c['n'] >= 2000 }
    assert_equal 10, k.length
    k.each do |c|
      assert_equal 'no_crossing', c['pool3']['status']
      ARM_LIST.each do |a|
        assert_equal 0.0, c['arms_t57'][a]['p_release']
        assert_equal 0.0, c['arms_t57'][a]['regret']
      end
    end
    data['cells'].each do |c|
      b = c['bias57']
      assert_equal b['flip_net'], b['e0_wrong'] - b['e3_wrong']
      assert_equal b['flip_net'], b['flip_a'] - b['flip_b']
    end
  end

  def test_measured_bias_and_flip_rows
    data = load_results('R66_T57_RESULTS.json')
    idx = data['cells'].to_h { |c| [[c['world'], c['M'], c['rho'], c['n']], c] }
    h24 = [0.0, 0.125, 0.25, 0.375, 0.5, 0.75, 0.9, 1.0].product([2000, 10_000, 20_000])
                                                 .map { |rho, n| idx.fetch(['H', 10_000, rho, n]) }
    h24.each do |c|
      b = c['bias57']
      assert_operator b['t3_rows'], :>=, 100
      assert_operator b['b3'], :>, 0.0
      assert_operator b['b3'], :>, b['b5'].abs
      assert_in_delta 0.0, b['b5'], 0.010
      assert_equal 'ok', c['pool3']['status']
    end
    [0.25, 0.375, 0.5].product([2000, 10_000, 20_000]).each do |rho, n|
      b = idx.fetch(['H', 10_000, rho, n])['bias57']
      assert_operator b['frac_t3_above_star'], :>=, 0.70
      assert_operator b['frac_t3_above_pool'], :>=, 0.70
      assert_in_delta 0.5, b['frac_t5_above_star'], 0.15
    end
    assert_equal 8, idx.fetch(['H', 10_000, 0.25, 10_000])['bias57']['flip_net']
    assert_equal 5, idx.fetch(['H', 10_000, 0.25, 20_000])['bias57']['flip_net']
  end

  def test_k3_audit_recomputes_from_stored_t56
    data = load_results('R66_T57_RESULTS.json')
    fresh = R66T57K3Audit.audit(R66T57K3Audit.load_cells)
    assert_equal fresh, data['k3_audit']
    assert_equal %w[E12_0.75 E12_1.0], fresh['survivors_recalibrated']
    assert_equal [], fresh['survivors_original']
    refute fresh['e0_passes_original_k3']
  end
end
