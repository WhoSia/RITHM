require 'minitest/autorun'
require 'tempfile'
require_relative 'aggregate_withdrawal'
class TestAggregateWithdrawal < Minitest::Test
  M=AggregateWithdrawal
  PATH=File.join(__dir__,'larcom_derived_daily.csv')
  def data;M.parse(PATH);end
  def altered(text)
    Tempfile.create('aggregate') do |f|
      f.write(text);f.flush;yield f.path
    end
  end
  def test_replay
    x=M.summarize(data); assert_equal 17342,x[:roster].values.sum
    assert_in_delta(-0.05732946419774191,x[:did],1e-14)
    refute_in_delta(-0.0569,x[:did],0.0001)
    assert_equal 20,x[:daily].size
    assert_in_delta x[:did],x[:post_prefix_did][6],1e-15
    assert_match /no randomization/,x[:inference]
  end
  def test_duplicate
    altered(File.read(PATH)+File.readlines(PATH)[1]){|p|assert_raises(ArgumentError){M.parse(p)}}
  end
  def test_noninteger
    altered(File.read(PATH).sub('0.8979183346677342','0.8979')){|p|assert_raises(ArgumentError){M.parse(p)}}
  end
  def test_missing_day
    altered(File.readlines(PATH).drop(0).reject{|l|l.start_with?('17,')}.join){|p|assert_raises(ArgumentError){M.parse(p)}}
  end
  def test_prepost_denominator
    d=data;d[19]['control'][1]-=1;assert_raises(ArgumentError){M.summarize(d)}
  end
  def test_during_count
    d=data;d[17]['control'][1]=5000;assert_raises(ArgumentError){M.summarize(d)}
  end
  def test_missing_bounds
    x=M.summarize(data);x[:during_missing_bounds].each_value{|a|assert_operator a[0],:<=,a[1];assert a.all?{|v|v.between?(0,1)}}
  end
end
