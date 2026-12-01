require 'minitest/autorun'
require_relative 'r66_t42_dependent_revision'
class TestR66T42 < Minitest::Test
  M=R66T42
  def test_moments_and_reciprocals
    (0..2).each { |k| assert_equal M.moment(M::W[0],k),M.moment(M::W[1],k) }
    assert_equal 4,M.moment(M::W[0],-1)
    assert_equal Rational(20,7),M.moment(M::W[1],-1)
  end
  def test_full_labelled_emission_equivalence
    [true,false].repeated_permutation(2).each do |routes|
      a,b=M::W.map { |w| M.emission(routes,w) }
      assert_equal a,b
      assert_equal 1,a.values.sum
      a.values.each { |p| assert_operator p,:>=,0 }
    end
  end
  def test_stochasticity_and_stationarity
    M::W.each do |w|
      (0..10).each do |i|
        p=M.transition(w,Rational(i,10)); pi=M.stationary(p)
        assert_equal 1,pi.sum
        pi.each { |v| assert_operator v,:>,0 }
        p.each { |row| assert_equal 1,row.sum; row.each { |v| assert_operator v,:>=,0 } }
        3.times { |j| assert_equal pi[j],3.times.sum { |k| pi[k]*p[k][j] } }
      end
    end
  end
  def test_common_shock_reversal
    base=M.cost(M.stationary(M.transition(M::W[0])))
    assert_equal M.transition(M::W[0]),M.transition(M::W[1])
    assert_equal Rational(33,20),base
    a,b=M::W.map { |w| M.cost(M.stationary(M.transition(w,1))) }
    assert_operator a,:<,base
    assert_operator b,:>,base
    assert_operator M.risk(base-a,b-base),:>,0
  end
  def test_persistent_types
    [true,false].repeated_permutation(2).each do |routes|
      a=M.persistent_emission(routes)
      # independently enumerate persistent assignment at baseline stationary snapshots
      b=Hash.new(0)
      M::TYPES.repeated_permutation(2).each do |types|
        [0,1,2].repeated_permutation(2).each do |cats|
          b[cats]+=routes.zip(types,cats).map { |r,q,c| M.categorical(r ? q : M::PERSIST_QB)[c] }.reduce(Rational(1,4),:*)
        end
      end
      assert_equal a,b
      assert_equal 1,a.values.sum
    end
    [true,false].each { |refresh| assert_equal Rational(1,2),M.persistent_p(0,refresh:refresh) }
    assert_operator M.persistent_p(1,refresh:false),:>,Rational(1,2)
    assert_operator M.persistent_p(1,refresh:true),:<,Rational(1,2)
    assert_equal Rational(1,9),M.lag_cov(refresh:false)
    assert_equal 0,M.lag_cov(refresh:true)
  end
  def test_general_finite_group_moment_twins
    (1..12).each do |m|
      q,w=M.moment_twins(m)
      (0..m).each { |k| assert_equal q.zip(w[0]).sum { |x,p| p*x**k },q.zip(w[1]).sum { |x,p| p*x**k } }
      assert_equal 1,w[0].sum
      assert_equal 1,w[1].sum
      assert_operator q.zip(w[0]).sum { |x,p| p/x },:>,q.zip(w[1]).sum { |x,p| p/x }
    end
  end
  def test_regret_equalizes
    g=Rational(3,7);h=Rational(2,5); a=g/(g+h)
    assert_equal g*(1-a),h*a
    assert_equal M.risk(g,h),h*a
  end
end
