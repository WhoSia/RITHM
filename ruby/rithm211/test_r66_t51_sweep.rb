# frozen_string_literal: true
require 'minitest/autorun'
require 'json'
require_relative 'r66_t50_exact'
require_relative 'r66_t50_estimators'
require_relative 'r66_t50_sim'
require_relative 'r66_t51_design'
require_relative 'r66_t51_diagnostics'
require_relative 'r66_t51_kernel'
class TestR66T51Sweep < Minitest::Test
  H = R66T50Exact::WORLD_H
  K = R66T50Exact::WORLD_K
  def test_reset_variance_coefficients_and_sds
    assert_in_delta 0.3, R66T51Design.reset_sd('H', 200), 1e-12
    assert_in_delta 0.09486832980505137, R66T51Design.reset_sd('H', 2000), 1e-9
    assert_in_delta 0.03, R66T51Design.reset_sd('H', 20_000), 1e-12
    assert_in_delta 12.086776859504132, R66T51Design::VAR_COEFF['K'], 1e-12
    assert_in_delta 0.24583304150890836, R66T51Design.reset_sd('K', 200), 1e-9
  end
  def test_exact_release_regions_and_crossovers
    c = R66T51Design.gap_and_crossover('H', 0.0)
    assert_in_delta 3.4467602700626374, c['region_e1'][0], 1e-9
    assert_nil c['region_e1'][1]
    assert_in_delta 58.80926935912515, c['n_star'], 1e-6
    c = R66T51Design.gap_and_crossover('H', 0.25)
    assert_in_delta 3.719059962453912, c['region_e1'][0], 1e-9
    assert_in_delta 5.222068048722615, c['region_e1'][1], 1e-9
    assert_in_delta 3.719059962453912, c['region_e2'][0], 1e-9
    assert_nil c['region_e2'][1]
    assert_in_delta 228.05795876647474, c['n_star'], 1e-6
    assert_in_delta 172.19026496973038, R66T51Design.gap_and_crossover('K', 0.0)['n_star'], 1e-6
    assert_nil R66T51Design.gap_and_crossover('H', 0.5)['region_e1']
    assert_nil R66T51Design.gap_and_crossover('K', 0.5)['region_e1']
  end
  def test_boundary_threshold_and_diagnostics
    assert_in_delta 4.0, R66T51Diagnostics.boundary_u(0.4, 0.19), 1e-12
    rows = [[0.4, 0.19, 0.0, 4.2], [0.4, 0.19, 0.0, 3.8], [0.4, 0.19, 0.0, 4.0]]
    d = R66T51Diagnostics.summarize(rows, 200, 18.0)
    assert_in_delta 4.0, d['u_mean'], 1e-12
    assert_equal 1.0, d['uB_valid']
    assert_in_delta 4.0, d['uB_mean'], 1e-12
    assert_in_delta 2.0 / 3.0, d['uB_crossing'], 1e-12
    assert_in_delta 0.3, d['u_sd_theory'], 1e-12
  end
  def test_kernel_parity_at_small_and_large_budgets
    skip 'rithm-kernels cdylib not built' unless R66T51Kernel.available?
    [200, 20_000].each do |n|
      args = { world: K, groups: 4, periods: 6, rho: 0.25, reps: 3, reset_n: n, seed: 20_261_232 }
      rb = R66T50Sim.simulate_cell(**args)
      kr = R66T51Kernel.simulate_cell(**args)
      refute_nil kr
      assert_equal rb.map { |r| r.map { |x| [x].pack('G') } },
                   kr.map { |r| r.map { |x| [x].pack('G') } }
    end
  end
  def test_kernel_rejects_non_t51_budget_and_disabled_mode
    assert_nil R66T51Kernel.simulate_cell(world: H, groups: 2, periods: 4, rho: 0.1, reps: 1,
                                          reset_n: 100, seed: 1)
    old = ENV['RITHM_KERNELS']
    ENV['RITHM_KERNELS'] = '0'
    assert_nil R66T51Kernel.simulate_cell(world: H, groups: 2, periods: 4, rho: 0.1, reps: 1,
                                          reset_n: 200, seed: 1)
  ensure
    ENV['RITHM_KERNELS'] = old
  end
  def test_saved_results_shape_and_t50_slice_identity
    path = File.join(__dir__, 'R66_T51_RESULTS.json')
    skip 'R66_T51_RESULTS.json not generated yet' unless File.file?(path)
    data = JSON.parse(File.read(path))
    assert_equal 36, data['cells'].length
    assert_equal [200, 2000, 20_000], data['design']['resets']
    assert(data['cells'].all? { |c| %w[E0 E1 E2 O1 O2 diag].all? { |k| c.key?(k) } })
    t50 = JSON.parse(File.read(File.join(__dir__, 'R66_T50_RESULTS.json')))
    t50_cells = t50['cells'].to_h { |c| [[c['world'], c['M'], c['rho']], c] }
    data['cells'].select { |c| c['n'] == 2000 }.each do |c|
      ref = t50_cells.fetch([c['world'], c['M'], c['rho']])
      %w[rho_sd_sqrtM O3_E0_disagreements].each { |k| assert_equal ref[k], c[k], k }
      %w[E0 E1 E2 O1 O2].each do |k|
        %w[p_release p_wrong regret projected].each do |f|
          assert_equal ref[k][f], c[k][f], "#{c['world']} #{c['M']} #{c['rho']} #{k}.#{f}"
        end
      end
    end
  end
end
