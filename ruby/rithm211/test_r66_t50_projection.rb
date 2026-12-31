# frozen_string_literal: true
require 'minitest/autorun'; require 'json'
require_relative 'r66_t50_exact'
require_relative 'r66_t50_cost'
require_relative 'r66_t50_invert'
require_relative 'r66_t50_sim'
require_relative 'r66_t50_kernel'
class TestR66T50Projection < Minitest::Test
  H = R66T50Exact::WORLD_H
  K = R66T50Exact::WORLD_K
  RHOS = { 'H' => [Rational(0), Rational(1, 4), Rational(1, 2), Rational(9, 10)], 'K' => [Rational(0), Rational(1, 2)] }.freeze
  COSTS = { ['H', '0/1'] => '15599/10010', ['H', '1/4'] => '6718087/4140910', ['H', '1/2'] => '334151/197990',
            ['H', '9/10'] => '509027/283550', ['K', '0/1'] => '1366396/799585', ['K', '1/2'] => '29461868/16752455' }.freeze
  def test_exact_moments_and_closed_form_recover_both_worlds
    assert_equal [Rational(2, 5), Rational(19, 100), Rational(4)], R66T50Exact.moments(H)
    assert_equal [Rational(2, 5), Rational(19, 100), Rational(35, 11)], R66T50Exact.moments(K)
    assert_equal H, R66T50Exact.invert_from_u(*R66T50Exact.moments(H))
    assert_equal K, R66T50Exact.invert_from_u(*R66T50Exact.moments(K))
  end
  def test_exact_full_release_costs_match_t49_frozen_objects
    RHOS.each do |name, rhos|
      world = R66T50Exact::WORLDS[name]
      rhos.each do |rho|
        got = R66T50Exact.exact_cost(world, Rational(1), rho).to_s
        assert_equal COSTS[[name, rho.to_s]], got, "#{name}@#{rho}"
      end
    end
  end
  def test_boundary_projection_recovers_h_from_common_moments
    assert_equal H, R66T50Exact.boundary_law(Rational(2, 5), Rational(19, 100))
    qs, ws, projected = R66T50Invert.invert_boundary(0.4, 0.19, 5.0)
    assert projected
    assert_in_delta 0.1, qs[0], 1e-12
    assert_in_delta 0.5, qs[1], 1e-12
    assert_in_delta 0.25, ws[0], 1e-12
    qs, ws, projected = R66T50Invert.invert_boundary(0.4, 0.19, 35.0 / 11)
    refute projected
    assert_in_delta 0.2, qs[0], 1e-12
    assert_in_delta 0.55, qs[1], 1e-12
    assert_in_delta 3.0 / 7, ws[0], 1e-12
  end
  def test_t49_inversion_and_release_rule
    qs, ws, projected = R66T50Invert.invert_t49(0.4, 0.19, 35.0 / 11)
    refute projected
    assert_in_delta 0.2, qs[0], 1e-12
    assert_in_delta 0.55, qs[1], 1e-12
    assert_in_delta 4.0 / 7, ws[1], 1e-12
    qs, _ws, projected = R66T50Invert.invert_t49(0.4, 0.19, 1.0)
    assert projected
    assert_equal 1, qs.size
    assert R66T50Invert.release_from_law([0.1, 0.5], [0.25, 0.75], 0.0)
    refute R66T50Invert.release_from_law([0.1, 0.5], [0.25, 0.75], 0.5)
    refute R66T50Invert.release_from_law([0.2, 0.55], [3.0 / 7, 4.0 / 7], 0.0)
    refute R66T50Invert.release_from_law([0.1, 0.5], [0.25, 0.75], Float::NAN)
  end
  def test_full_cost_matches_exact_rational_at_t50_cells
    RHOS.each do |name, rhos|
      world = R66T50Exact::WORLDS[name]
      qs = world.map { |q, _| q.to_f }
      ws = world.map { |_, w| w.to_f }
      rhos.each do |rho|
        exact = R66T50Exact.exact_cost(world, Rational(1), rho).to_f
        assert_in_delta exact, R66T50Cost.full_cost_float(qs, ws, rho.to_f), 1e-12
      end
    end
  end
  def test_ruby_simulator_matches_kernel_bit_for_bit
    skip 'rithm-kernels cdylib not built' unless R66T50Kernel.available?
    %w[H K].each do |name|
      args = { world: R66T50Exact::WORLDS[name], groups: 4, periods: 6, rho: 0.25, reps: 3,
               reset_n: 20, seed: 20261232 }
      rb = R66T50Sim.simulate_cell(**args)
      kr = R66T50Kernel.simulate_cell(**args)
      refute_nil kr
      assert_equal rb.map { |r| r.map { |x| [x].pack('G') } },
                   kr.map { |r| r.map { |x| [x].pack('G') } }
    end
  end
  def test_kernel_rejects_invalid_arguments_and_disabled_mode
    assert_nil R66T50Kernel.simulate_cell(world: H, groups: 0, periods: 4, rho: 0.1, reps: 1,
                                          reset_n: 5, seed: 1)
    assert_nil R66T50Kernel.simulate_cell(world: H, groups: 2, periods: 4, rho: 1.0, reps: 1,
                                          reset_n: 5, seed: 1)
    old = ENV['RITHM_KERNELS']
    ENV['RITHM_KERNELS'] = '0'
    assert_nil R66T50Kernel.simulate_cell(world: H, groups: 2, periods: 4, rho: 0.1, reps: 1,
                                          reset_n: 5, seed: 1)
  ensure
    ENV['RITHM_KERNELS'] = old
  end
  def test_saved_results_shape
    path = File.join(__dir__, 'R66_T50_RESULTS.json')
    skip 'R66_T50_RESULTS.json not generated yet' unless File.file?(path)
    data = JSON.parse(File.read(path))
    assert_equal 12, data['cells'].length
    assert_equal 20_261_232, data['seed']
    assert(data['cells'].all? { |c| %w[E0 E1 E2 O1 O2].all? { |k| c.key?(k) } })
    assert_equal [%w[1/10 1/4], %w[1/2 3/4]], data['exact']['worlds']['H']['boundary_from_m1m2']
  end
end
