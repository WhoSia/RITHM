require 'minitest/autorun'
require_relative 'r66_t40_joint'
class TestR66T40Joint < Minitest::Test
  J=RithmT40::Joint
  def test_normalization_and_empty_prior
    (0..6).each do |n|
      a,b=J.laws(Hash.new(0),n);assert_equal a,b
      assert_in_delta 1,a.values.sum,1e-12
      assert a.values.all?(&:positive?)
    end
  end
  def test_matched_fold_and_joint_signal
    rows=%w[a b c].flat_map{|s|20.times.map{|i|[s,'1',3,i.even? ? 0 : 3,i.even? ? 0 : 3]}}
    r=J.evaluate(rows,reps:100);assert_equal 60,r[:targets];assert_equal 3,r[:joint_better_sessions]
    assert_operator r[:joint_logloss],:<,r[:independent_logloss]
    assert_equal r,J.evaluate(rows,reps:100)
  end
end
