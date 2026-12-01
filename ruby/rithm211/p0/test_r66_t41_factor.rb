require 'minitest/autorun'
require_relative 'r66_t41_factor'
class TestR66T41Factor < Minitest::Test
  F=RithmT41::Factor; M=RithmT41::Measurement
  def test_catalog
    z=F.audit;assert_equal 441,z[:role_multiset_worlds];assert_equal 441,z[:joint_laws];assert_equal 15,z[:gate_count_laws];assert_equal 9,z[:switch_count_laws]
  end
  def test_permutation_and_zero_switch_exception
    a=[[1r/4,1r/8],[3r/4,1r/4]];b=[[1r/2,1r/8],[1r/4,1r/4]]
    assert_equal F.law(a,b),F.law(a.reverse,b.reverse)
    assert_equal F.law(*F.released(a,b,1r/2)),F.law(*F.released(a.reverse,b.reverse,1r/2))
    a=[[1r/4,0],[1r/2,1r/8]];b=[[3r/4,0],[1r/2,1r/8]]
    assert_equal F.law(a,b),F.law([b[0],a[1]],[a[0],b[1]])
    assert_raises(ArgumentError){F.released([[0,0]],[],1)}
  end
end
