require 'minitest/autorun'
require_relative 'r66_t41_measurement'
class TestR66T41Measurement < Minitest::Test
  M=RithmT41::Measurement;I=M::I
  def test_exact_joint_covariance
    (0..6).each do |n|
      q=3r/10;r=7r/10;k=1r/100;h=M.law(n,q,r,k);a,b=I.rates(n,k)
      assert_equal 1,h.values.sum;assert_equal n*a*(1-q),M.cov(h,0,1);assert_equal (6-n)*b*(1-r),M.cov(h,0,2)
      assert_equal I.binomial(n,a).concat([0]*(6-n)),M.marginal(h,1)
    end
    a=M.law(3,3r/10,7r/10,1r/100);b=M.law(3,7r/10,3r/10,1r/100)
    assert_equal M.marginal(a,0),M.marginal(b,0);refute_equal a,b
  end
  def test_regret
    assert_equal 6r/5,M.risk(1r/2,1r/2,2r,3r,20)
    assert_equal 0,M.risk(1r,0r,2r,3r,1)
    x=M.audit;assert x[:local_gate_law_equal]
    [x[:global],x[:localized]].each{|v|v[:sensors].each_value{|s|assert s[:risks].values.each_cons(2).all?{|a,b|a>=b-1e-12}}}
  end
end
