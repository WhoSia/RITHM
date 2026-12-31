# frozen_string_literal: true
require 'minitest/autorun'
require 'json'
require_relative 'r66_t46_exact'
require_relative 'r66_t46_bounds'
require_relative 'r66_t49_exact'

class TestR66T46T49Exact < Minitest::Test
  E = R66T46Exact

  def load_exact(file)
    JSON.parse(File.read(File.join(__dir__, file))).fetch('exact')
  end

  def test_transition_rows_and_stationary_distribution
    [Rational(0), Rational(1, 4), Rational(9, 10)].each do |rho|
      m, states = E.transition(E::WORLD_H, 1, rho)
      assert_equal 6, m.size
      assert_equal 6, states.uniq.size
      m.each { |row| assert_equal Rational(1), row.sum }
      pi = E.stationary(m)
      assert_equal Rational(1), pi.sum
      assert(pi.all? { |x| x >= 0 })
    end
    assert_raises(ArgumentError) { E.transition(E::WORLD_H, 1, Rational(1)) }
  end

  def test_exact_costs_and_rat_format
    assert_equal Rational(33, 20), E.stationary_cost(E::WORLD_H, 0, Rational(0))
    assert_equal '15599/10010', E.rat(E.stationary_cost(E::WORLD_H, 1, Rational(0)))
    assert_equal '0', E.rat(Rational(0))
    assert_equal '4', E.rat(Rational(4))
    grid = (0...20).map { |i| E.stationary_cost(E::WORLD_H, 1, Rational(i, 20)) }
    assert(grid.each_cons(2).all? { |a, b| a < b })
  end

  def test_t46_exact_summary_reproduces_registered_bytes
    ref = load_exact('R66_T46_RESULTS.json')
    got = R66T46Bounds.exact_summary
    assert_equal ref, got
    assert_equal JSON.generate(ref), JSON.generate(got)
  end

  def test_t49_exact_summary_reproduces_registered_bytes
    ref = load_exact('R66_T49_RESULTS.json')
    got = R66T49Exact.exact_summary
    assert_equal ref, got
    assert_equal JSON.generate(ref), JSON.generate(got)
    world = [[Rational(1, 10), Rational(1, 4)], [Rational(1, 2), Rational(3, 4)]]
    assert_equal world, R66T49Exact.invert_exact(Rational(2, 5), Rational(19, 100), Rational(4))
    assert_raises(ArgumentError) do
      R66T49Exact.invert_exact(Rational(2, 5), Rational(19, 100), Rational(1))
    end
  end
end
