require 'minitest/autorun'
require_relative 'withdrawal_panel'
class TestWithdrawalPanel < Minitest::Test
  def rows
    %w[temporary never].flat_map do |arm|
      (1..2).flat_map do |i|
        (1..6).map { |t| {actor: "#{arm}#{i}",unit: "#{arm}#{i}",arm: arm,period:t,active: (arm=='temporary' && (3..4).cover?(t) ? 1 : 0),route: (arm=='temporary' && t>=3 ? 'B' : 'A')} }
      end
    end
  end
  def run_panel(r)
    WithdrawalPanel.analyze(r,roster: rows.map { |x| x[:actor] }.uniq,pre:1..2,during:3..4,post:5..6)
  end
  def test_persistence
    x=run_panel(rows); assert_equal [1.0,1.0],x[:post_did_bounds];assert_equal [1.0,1.0],x[:during_did_bounds];assert_equal 4,x[:actors]
    assert_match /descriptive/,x[:interpretation]
  end
  def test_missing_post
    r=rows.reject { |x| x[:actor]=='temporary1' && x[:period]==6 };assert_equal [0.75,1.0],run_panel(r)[:post_did_bounds]
  end
  def test_duplicate
    r=rows;assert_raises(ArgumentError){run_panel(r+[r[0]])}
  end
  def test_wrong_exposure
    r=rows;r.find{|x|x[:arm]=='temporary' && x[:period]==5}[:active]=1;assert_raises(ArgumentError){run_panel(r)}
  end
  def test_mixed_cluster
    r=rows;r.each{|x|x[:unit]='same'};assert_raises(ArgumentError){run_panel(r)}
  end
  def test_modal_tie
    r=rows;r[0][:route]='B';assert_raises(ArgumentError){run_panel(r)}
  end
  def test_missing_actor
    assert_raises(ArgumentError){run_panel(rows.reject{|x|x[:actor]=='temporary1'})}
  end
  def test_missing_pre
    r=rows.drop(1);assert_raises(KeyError){run_panel(r)}
  end
end
