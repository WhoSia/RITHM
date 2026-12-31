# frozen_string_literal: true

require 'minitest/autorun'
require 'json'
require_relative 'r66_t48_exact'

class TestR66T48Exact < Minitest::Test
  RESULTS = JSON.parse(File.read(File.join(__dir__, 'R66_T48_RESULTS.json')))

  def test_exact_cells_match_registered_python_results
    RESULTS.fetch('exact_cells').each do |cell|
      dose = Rational(cell.fetch('dose'))
      rho = Rational(cell.fetch('rho'))
      got = R66T48Exact.exact_t48(dose, rho)
      welfare = R66T48Exact.stationary_cost(dose, rho) - R66T48Exact::BASELINE
      assert_equal cell.fetch('welfare_change_exact'), welfare.to_s
      assert_equal cell.fetch('reachable_states'), got[:states]
      %w[pi2 p1 a_star da_star c1 dc1].each do |key|
        assert_equal cell.fetch("#{key}_exact"), got[key.to_sym].to_s, "#{cell['dose']}@#{cell['rho']} #{key}"
      end
      assert_equal cell.fetch('omega_exact'), [got[:O11], got[:O12], got[:O22]].map(&:to_s)
      assert_equal cell.fetch('D_exact'), [got[:D1], got[:D2]].map(&:to_s)
      %w[c_A c_C c_joint ratio corr].each do |key|
        assert_in_delta cell.fetch(key), got[key.to_sym], 1e-14, "#{cell['dose']}@#{cell['rho']} #{key}"
      end
    end
  end

  def test_grid_scans_match_registered_python_results
    RESULTS.fetch('grid_scans').each do |want|
      dose = Rational(want.fetch('dose'))
      got = R66T48Exact.scan_laws(dose, steps: want.fetch('steps'))
      assert_equal dose, got[:dose]
      %w[c1_equals_a_star_at_zero c1_below_a_star_above_zero dc1_negative_above_zero
         ratio_decreasing linear_law_d1_ok].each do |key|
        if want.fetch(key).nil?
          assert_nil got[key.to_sym], "#{want['dose']} #{key}"
        else
          assert_equal want.fetch(key), got[key.to_sym], "#{want['dose']} #{key}"
        end
      end
      %w[min_gap_above_zero_decimal ratio_at_zero ratio_at_last].each do |key|
        assert_in_delta want.fetch(key), got[key.to_sym], 1e-12, "#{want['dose']} #{key}"
      end
    end
  end

  def test_dose_one_linear_lag_law
    5.times do |i|
      rho = Rational(i, 5)
      law = R66T48Exact.exact_t48(Rational(1), rho)
      assert_equal (2 - rho) / 5, law[:c1]
      assert_equal Rational(-1, 5), law[:dc1]
    end
  end
end
