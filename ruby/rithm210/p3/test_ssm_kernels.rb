# frozen_string_literal: true

require 'minitest/autorun'
require_relative 'ssm_generative'
require_relative 'ssm_activity'
require_relative 'ssm_kernels'

class TestRithm210SSMKernels < Minitest::Test
  REPLICATES = 120
  SEED = 20261104

  def with_kernels(value)
    old = ENV['RITHM_KERNELS']
    ENV['RITHM_KERNELS'] = value
    yield
  ensure
    ENV['RITHM_KERNELS'] = old
  end

  def setup
    skip 'rithm-kernels cdylib not built (cargo build --release --offline)' unless RithmKernelsRb.available?
  end

  def test_generative_run_matches_ruby_fallback
    fallback = with_kernels('0') { Rithm210GenerativeSSM.run(replicates: REPLICATES, seed: SEED) }
    fast = with_kernels('1') { Rithm210GenerativeSSM.run(replicates: REPLICATES, seed: SEED) }
    refute_nil RithmKernelsRb.ssm_run_stats(replicates: REPLICATES, seed: SEED)
    assert_equal fallback, fast
  end

  def test_activity_run_matches_ruby_fallback
    fallback = with_kernels('0') { Rithm210GenerativeSSMActivity.run(replicates: REPLICATES, seed: SEED) }
    fast = with_kernels('1') { Rithm210GenerativeSSMActivity.run(replicates: REPLICATES, seed: SEED) }
    refute_nil RithmKernelsRb.ssm_run_activity(replicates: REPLICATES, seed: SEED)
    assert_equal fallback, fast
  end

  def test_bridge_rejects_out_of_range_seed_and_disabled_mode
    assert_nil RithmKernelsRb.ssm_run_stats(replicates: REPLICATES, seed: -1)
    assert_nil RithmKernelsRb.ssm_run_activity(replicates: REPLICATES, seed: 1 << 32)
    with_kernels('0') { assert_nil RithmKernelsRb.ssm_run_stats(replicates: REPLICATES, seed: SEED) }
  end
end
