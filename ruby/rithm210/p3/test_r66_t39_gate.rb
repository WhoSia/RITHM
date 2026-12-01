require 'minitest/autorun'
require_relative 'r66_t39_gate'
class TestR66T39Gate < Minitest::Test
  G=RithmT39::Gate;S=G::S
  def test_shared_gate_example
    x=G.example;assert_equal 1.5,x[:baseline_stationary_cost]
    x[:worlds].each do |w|
      t=w[:theta];assert_in_delta 3*t,w[:stationary_cost],1e-12
      x[:horizons].zip(w[:costs]).each do |h,j|
        assert_equal t<=>0.5,j<=>(1.5*h)
      end
    end
  end
  def test_general_reweighting_and_box
    rng=Random.new(3901)
    30.times do
      n=rng.rand(2..6);p=Array.new(n){w=Array.new(n){rng.rand(1..12)};w.map{|x|Rational(x,w.sum)}}
      pi=G.stationary(p);assert_equal pi,p.transpose.map{|r|S.dot(r,pi)}
      low=p.each_index.map{|i|1-p[i][i]};q=low.map{|x|x+(1-x)*rng.rand(0..10)/10r};k=G.release(p,q)
      assert_equal G.stationary(k),G.reweight(pi,q)
      assert_equal p,k.each_with_index.map{|row,i|row.each_with_index.map{|v,j|q[i]*v+(i==j ? 1-q[i] : 0)}}
      c=Array.new(n){rng.rand(0..10)};lo,hi=G.bounds(pi,c,low)
      vertices=low.map{|x|[x,1r]}.reduce([[]]){|a,b|a.product(b).map{|u,v|u+[v]}}
      assert_equal [lo,hi],vertices.map{|v|S.dot(G.reweight(pi,v),c)}.minmax
      assert S.dot(G.reweight(pi,q),c).between?(lo,hi)
    end
    assert_raises(ArgumentError){G.release([[0,1],[1,0]],[1r/2,1])}
    assert_raises(ArgumentError){G.stationary([[1,0],[0,1]])}
  end
end
