require 'minitest/autorun'
require_relative 'moment_audit'
class MomentAuditTest < Minitest::Test
 def test_cost
  (0..18).each{|s|assert_equal((18-s)*(6+2*(18-s))+s*(12+3*s),cost(s))}
  assert_equal 7,(0..18).min_by{|s|cost(s)}
 end
 def test_rounding
  r=compute(sample:true)
  assert_equal [[1,1]]*10,r[:sessions].map{|s|s[:counts]}
  assert_equal [[0,0]]*10,compute(sample:false)[:sessions].map{|s|s[:counts]}
  assert_equal [-Rational(41,75)]*2,r[:all_minus_control][:pay]
  r[:sessions].each{|s|assert_equal s[:delta][:pay][0],s[:delta][:location][0]+s[:delta][:dispersion][0]}
 end
 def test_impossible
  assert_empty options(5.82,2.45,10,sample:true)
 end
end
