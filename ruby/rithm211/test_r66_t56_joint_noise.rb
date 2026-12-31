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
