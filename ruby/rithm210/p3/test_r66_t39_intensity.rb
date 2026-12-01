require 'minitest/autorun'
require_relative 'r66_t39_intensity'
class TestR66T39Intensity < Minitest::Test
  I=RithmT39::Intensity; G=I::G; S=I::S
  def test_exact_sign_change_and_reweighting
    p=[[19r/20,1r/20,0],[1r/20,9r/10,1r/20],[0,1r/20,19r/20]];q=[1r/10,3r/10,3r/20];c=[0,3,12];pi=G.stationary(p)
    assert_equal [p,[1,1,1]],I.lifted(p,q,0)
    assert_equal [G.release(p,q),q],I.lifted(p,q,1)
    ((0..20).map{|i|i/20r}+[9r/19]).each do |a|
      k,w=I.lifted(p,q,a);v=G.reweight(pi,w);assert_equal G.stationary(k),v
      assert_equal -10*a*(19*a-9)/(767*a*a+306*a+27),S.dot(v,c)-5
    end
    assert_raises(ArgumentError){I.lifted(p,q,2)}
  end
end
