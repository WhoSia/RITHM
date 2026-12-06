require 'minitest/autorun'
require_relative 'appendix_audit'
class TestAppendixAudit < Minitest::Test
  def test_profiles
    rows=AppendixAudit.profiles
    assert_equal 72,rows.length
    rows.each do |r|
      p=r[:p]; k=r[:k]; m=r[:m]; s=r[:s]
      assert_operator p,:>,0
      assert_operator p,:<,1
      # Expected payoff of a mixing actor conditional on own action
      assert_equal 34-2*(m+1+(k-1)*p),28-3*(s+1+(k-1)*(1-p))
      # Pure players have no profitable unilateral deviation
      assert_operator 34-2*(m+k*p),:>=,28-3*(s+1+k*(1-p)) if m>0
      assert_operator 28-3*(s+k*(1-p)),:>=,34-2*(m+1+k*p) if s>0
      assert_equal 2*r[:var_s],r[:iid_switch]
    end
  end
  def test_cyclic_identity
    # Each binary column is an actor, cyclic lag is paired with its predecessor.
    rng=Random.new(20261207)
    100.times do
      rows=Array.new(50){Array.new(18){rng.rand(2)}}
      mu=rows.transpose.map{|x|Rational(x.sum,50)}
      var=mu.sum{|p|p*(1-p)}
      totals=rows.map(&:sum); sv=Rational(totals.sum{|s|s*s},50)-Rational(totals.sum,50)**2
      lag=18.times.sum{|i|Rational(50.times.sum{|t|rows[t][i]*rows[t-1][i]},50)-mu[i]**2}
      switches=Rational(50.times.sum{|t|18.times.count{|i|rows[t][i]!=rows[t-1][i]}},50)
      assert_equal 2*sv-switches,2*(sv-var)+2*lag
    end
  end
end
