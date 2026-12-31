# frozen_string_literal: true

# RITHM R66 1:1 Ruby port of verify_feasibility.py (ashraf_moments): the same
# 50-step integer bitset DP over the registered moment_results.json targets,
# with byte-identical stdout and an assert on every target (Ruby Integer bit
# operations are exact at any width, so no truncation workaround is needed).
require 'json'

module VerifyFeasibility
  PATH = File.join(__dir__, 'moment_results.json')

  module_function

  # Ruby port of the Python __main__ body: returns the single stdout line.
  def summary(path = PATH)
    r = JSON.parse(File.read(path))['sample']
    targets = r['sessions'].flat_map { |s| s['moments'].map { |x| x[0] } }
    m = targets.map(&:first).max
    qmax = targets.map(&:last).max
    mask = (1 << (qmax + 1)) - 1
    a = Array.new(m + 1, 0)
    a[0] = 1
    50.times do
      b = Array.new(m + 1, 0)
      a.each_with_index do |v, s|
        next if v.zero?
        (0..[18, m - s].min).each { |x| b[s + x] |= v << (x * x) }
      end
      a = b.map { |v| v & mask }
    end
    ok = targets.all? { |s, q| ((a[s] >> q) & 1) == 1 }
    raise 'infeasible moment pair' unless ok
    "Feasible integer moment pairs: #{targets.length}/#{targets.length}"
  end
end

puts VerifyFeasibility.summary if $PROGRAM_NAME == __FILE__
