# frozen_string_literal: true

# Ruby benchmark for the native-Ruby T46/T49 exact summaries. The Python
# reference is the same call in r66_t46_finite_persistence.exact_summary and
# r66_t49_combined_fiber.exact_summary (timings recorded in TEST_RECEIPT_T55).
require 'benchmark'
require_relative 'r66_t46_bounds'
require_relative 'r66_t49_exact'

runs = (ENV['BENCH_RUNS'] || 3).to_i
t46 = Benchmark.realtime { runs.times { R66T46Bounds.exact_summary } }
t49 = Benchmark.realtime { runs.times { R66T49Exact.exact_summary } }
puts "ruby T46 exact_summary #{(t46 / runs).round(4)} s"
puts "ruby T49 exact_summary #{(t49 / runs).round(4)} s"
