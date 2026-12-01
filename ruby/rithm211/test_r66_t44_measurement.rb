require 'minitest/autorun'
require_relative 'r66_t44_measurement'
class TestR66T44 < Minitest::Test
  M=R66T44
  def test_continuous_regret_certificate
    lo,hi=M.certificate
    assert_operator lo,:>,Rational(54911,1000000)
    assert_operator hi,:<,Rational(54912,1000000)
    assert_operator hi-lo,:<,Rational(3,100000000)
  end
  def test_sensor_laws_and_coarsening
    [M::M::L,M::M::H].each do |u|
      (0..10).each do |i|
        d=Rational(i,10)
        p=M.sensor_law(d,u,joint:true);q=M.sensor_law(d,u,joint:false)
        assert_equal 1,p.sum
        assert_equal 1,q.sum
        assert p.all?{|x| x>0}
        assert_equal q[1],p[1]/2+p[2]
        [0,1,2,5].each do |n|
          assert_equal 1,M.sample_law(p,n).sum
          assert_equal 1,M.sample_law(q,n).sum
        end
      end
    end
  end
  def test_minimax_randomization
    assert_equal Rational(1,2),M.minimax([1],[1],1,1)[:risk]
    assert_equal Rational(1,4),M.minimax([Rational(3,4),Rational(1,4)],[Rational(1,4),Rational(3,4)],1,1)[:risk]
    [Rational(1,4),Rational(1,2),1.to_r].each do |d|
      old=nil
      [0,1,2,5,10,20].each do |n|
        j=M.binary_sensor(d,n,joint:true)[:risk]; a=M.binary_sensor(d,n,joint:false)[:risk]
        assert_operator j,:<=,a
        assert_operator j,:<=,old if old
        old=j
      end
    end
  end
  def test_same_u_irreducible_ambiguity
    w=M.same_u_witness; u=w[:u]
    (0..10).each do |i|
      d=Rational(i,10)
      assert_equal M.sensor_law(d,u,v:w[:lower],joint:false),M.sensor_law(d,u,v:w[:upper],joint:false)
      refute_equal M.sensor_law(d,u,v:w[:lower],joint:true),M.sensor_law(d,u,v:w[:upper],joint:true) if i>0
    end
    assert_operator w[:randomized_floor],:>,Rational(111,1000000)
    assert_equal M.same_u_binary(1.to_r,0,joint:false),M.same_u_binary(1.to_r,20,joint:false)
    assert_operator M.same_u_binary(1.to_r,20,joint:true),:<,M.same_u_binary(1.to_r,20,joint:false)
  end
  def test_uniform_confidence_multiplier
    assert_equal 32,M.confidence_multiplier(1.to_r)
    assert_equal Rational(416,5),M.confidence_multiplier(Rational(1,2))
    assert_raises(ArgumentError){M.confidence_multiplier(0)}
    assert_operator M.sufficient_n(1.to_r,0.05,0.05),:<,M.sufficient_n(Rational(1,2),0.05,0.05)
  end
end
