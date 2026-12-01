require 'minitest/autorun'
require_relative 'r66_t40_individual'
class TestR66T40Individual < Minitest::Test
  I=RithmT40::Individual; G=I::G; S=I::S
  def test_alias_and_reversal
    [0r,1r/100,1r/50].each do |k|
      p=I.kernel(3r/10,k,0);assert_equal p,I.kernel(7r/10,k,0)
      pi=G.stationary(p);assert_equal pi.reverse,pi
      assert_equal I.pooled_gate_count(pi,3r/10),I.pooled_gate_count(pi,7r/10)
      var=pi.each_with_index.sum{|w,n|w*(n-3)**2}
      assert_equal -2*var/5,I.gate_covariance(pi,3r/10)
      assert_equal 2*var/5,I.gate_covariance(pi,7r/10)
      j=S.dot(pi,I::C)
      assert_operator S.dot(G.stationary(I.kernel(3r/10,k,1)),I::C),:>,j
      assert_operator S.dot(G.stationary(I.kernel(7r/10,k,1)),I::C),:<,j
    end
  end
  def test_independent_limit_and_bias
    p=I.kernel(1r/2,0,0);assert_equal I.binomial(6,1r/2),G.stationary(p)
    [3r/10,7r/10].each do |t|
      r=I.kernel(t,0,1);assert_equal I.binomial(6,t),G.stationary(r)
      h=I.bias(r,I::C);pi=G.stationary(r);j=S.dot(pi,I::C)
      assert_equal 0,S.dot(pi,h)
      assert_equal I::C.map{|x|x-j},h.zip(S.apply(r,h)).map{|a,b|a-b}
      q=I.kernel(t,1r/100,1);mu=G.stationary(q)
      gap=S.dot(mu,I::C)-j;tv=q.zip(r).map{|a,b|a.zip(b).sum{|x,y|(x-y).abs}/2r}.max
      assert_equal gap,S.dot(mu,S.apply(q,h).zip(S.apply(r,h)).map{|a,b|a-b})
      assert_operator gap.abs,:<=,tv*(h.max-h.min)
    end
    assert_raises(ArgumentError){I.kernel(1r/100,0,1)}
  end
end
