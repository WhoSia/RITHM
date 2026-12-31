# frozen_string_literal: true
require 'minitest/autorun'
require 'json'
require 'digest'
require 'tempfile'
require_relative 'verify_feasibility'

class VerifyFeasibilityTest < Minitest::Test
  # sha256 of the Python stdout bytes: "Feasible integer moment pairs: 20/20\n"
  PY_STDOUT_SHA256 = '0e7516370a1448e54788b4463bf609c2e59cab957d43383b3df93d048d3c83a1'

  def test_stdout_matches_python_bytes
    line = VerifyFeasibility.summary
    assert_equal 'Feasible integer moment pairs: 20/20', line
    assert_equal PY_STDOUT_SHA256, Digest::SHA256.hexdigest("#{line}\n")
  end

  def test_registered_target_count
    r = JSON.parse(File.read(VerifyFeasibility::PATH))['sample']
    targets = r['sessions'].flat_map { |s| s['moments'].map { |x| x[0] } }
    assert_equal 20, targets.length
    assert_equal [[291, 1987]], [[targets.first.first, targets.first.last]]
  end

  def test_infeasible_target_raises
    data = { 'sample' => { 'sessions' => [{ 'moments' => [[[1, 3]]] }] } }
    Tempfile.create(['feasibility', '.json']) do |f|
      f.write(JSON.generate(data))
      f.close
      err = assert_raises(RuntimeError) { VerifyFeasibility.summary(f.path) }
      assert_equal 'infeasible moment pair', err.message
    end
  end
end
