require 'minitest/autorun'
require_relative 'r66_t45_persistence'
class TestR66T45Persistence < Minitest::Test
  M=R66T45Persistence
  def test_iid_agrees_with_t43
    M::WORLDS.each do |w|
      u=w.sum{|q,p|p/q};v=w.sum{|q,p|p/q**2}
      (0..10).each{|i|d=Rational(i,10);assert_equal M::T.cost(d,u,v),M.cost(w,d,0)}
    end
  end
  def test_augmented_stationary_and_baseline
    M::WORLDS.each do |w|
      [0,Rational(1,2),Rational(9,10)].each do |rho|
        assert_equal Rational(33,20),M.cost(w,0,rho)
        [0,Rational(1,2),1].each do |d|
          p=M.transition(w,d,rho);pi=M::M.stationary(p)
          p.each{|row|assert_equal 1,row.sum;assert row.all?{|x|x>=0}}
          assert_equal 1,pi.sum
          assert pi.all?{|x|x>0}
          pi.size.times{|j|assert_equal pi[j],pi.size.times.sum{|k|pi[k]*p[k][j]}}
          w.each_index{|z|assert_equal w[z][1],(0..2).sum{|n|pi[2*n+z]}}
        end
      end
    end
  end
  def test_persistence_reversal
    w=M::WORLDS.first
    assert_operator M.cost(w,1,0),:<,Rational(33,20)
    assert_operator M.cost(w,1,Rational(1,2)),:>,Rational(33,20)
    assert_raises(ArgumentError){M.transition(w,1,1)}
    M::WORLDS.each{|w|assert_equal 0,M.baseline_gate_lag_cov(w,0);assert_equal Rational(1,54),M.baseline_gate_lag_cov(w,Rational(1,2))}
  end
end
