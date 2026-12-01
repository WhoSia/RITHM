require 'minitest/autorun'
require_relative 'r66_t39_source'
class TestR66T39Source < Minitest::Test
  X=RithmT39::Source
  def test_coherent_smoothing_and_hidden_churn
    a=Array.new(7){|i|Array.new(8){|j|j==i || j==7 ? 10 : 1}}
    p=X.evaluate(a);assert_equal p[:net],p[:gross]
    b=a.map(&:dup);b[4][7]=0;q=X.evaluate(b)
    assert_equal p[:baseline],q[:baseline];assert_equal p[:net],q[:net]
    assert_operator q[:reduction],:>,0
    assert_equal q[:net_lower][4]+10r/23,q[:gross_lower][4]
    assert_equal a.map{|r|r.map{|v|2*v}},X.combine([a,a])
  end
end
