require 'minitest/autorun'
require_relative 'r66_t43_moment_bounds'
class TestR66T43 < Minitest::Test
  M=R66T43
  def test_endpoints
    [[[[Rational(7,20),Rational(12,13)],[1,Rational(1,13)]],M::L],[[[Rational(1,10),Rational(1,4)],[Rational(1,2),Rational(3,4)]],M::H]].each do |pairs,u|
      assert_equal 1,pairs.sum{|q,p| p}
      assert_equal Rational(2,5),pairs.sum{|q,p| p*q}
      assert_equal Rational(19,100),pairs.sum{|q,p| p*q*q}
      assert_equal u,pairs.sum{|q,p| p/q}
      assert_equal M.lower(u),pairs.sum{|q,p| p/q**2}
      assert_equal M.lower(u),M.upper(u)
    end
  end
  def test_bounds_and_recovery
    (0..20).each do |i|
      t=Rational(i,20); low,high=M.bounds(t)
      (0..20).each do |j|
        u=M::L+(M::H-M::L)*Rational(j,20)
        [M.lower(u),(M.lower(u)+M.upper(u))/2,M.upper(u)].each do |v|
          assert M.feasible?(u,v)
          cost=M.cost(t,u,v); assert_operator cost,:>=,low; assert_operator cost,:<=,high
          a,c,b=M.rates(t,u,v); assert_operator c,:>=,a*a; assert_operator c,:<=,a
          assert_equal [u,v],M.recover(t,a,c) if t>0
        end
      end
    end
  end
  def test_regret
    assert_equal [Rational(15599,10010),Rational(3945212,2141855)],M.bounds(1)
    assert_equal [Rational(157212157,486462078),Rational(120714007,1945848312)],M.binary_regret(1)
    assert_equal [M::BASE,M::BASE],M.bounds(0)
    assert_raises(ArgumentError){M.recover(0,Rational(1,10),Rational(1,100))}
    assert_raises(ArgumentError){M.cost(1,4,Rational(27))}
  end
end
