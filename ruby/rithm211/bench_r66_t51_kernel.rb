#!/usr/bin/env ruby
# frozen_string_literal: true

# Benchmark the Rust R66-T51 reset-budget kernel against the pure-Ruby T50
# fallback at the largest reset budget. Each mode runs in a fresh Ruby child
# with RITHM_KERNELS=0 and =1; the parent checks an exact result digest across
# modes and writes workload,before_ms,after_ms,speedup,parity.
# Usage: ruby ruby/rithm211/bench_r66_t51_kernel.rb --out bench.csv
require 'json'
require 'digest'
require 'rbconfig'
require_relative 'r66_t50_exact'
require_relative 'r66_t50_sim'
require_relative 'r66_t51_kernel'

WORKLOAD = { groups: 50, periods: 40, rho: 0.25, reps: 100, reset_n: 20_000,
             seed: 20_261_232 }.freeze

def run_workload
  args = WORKLOAD.merge(world: R66T50Exact::WORLD_H)
  t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  rows = R66T51Kernel.simulate_cell(**args) || R66T50Sim.simulate_cell(**args)
  elapsed = (Process.clock_gettime(Process::CLOCK_MONOTONIC) - t0) * 1000.0
  [elapsed, rows]
end

def child(repeats)
  times = []
  digest = nil
  repeats.times do
    elapsed, rows = run_workload
    times << elapsed
    digest = Digest::SHA256.hexdigest(rows.map { |r| r.map { |x| [x].pack('G') } }.join)
  end
  puts JSON.generate(min_ms: times.min, digest: digest)
end

def parent(out_path, repeats)
  results = {}
  %w[0 1].each do |mode|
    out = IO.popen({ 'RITHM_KERNELS' => mode },
                   [RbConfig.ruby, __FILE__, '--child', repeats.to_s], &:read)
    results[mode] = JSON.parse(out.lines.last)
  end
  parity = results['0']['digest'] == results['1']['digest'] ? 'exact' : 'MISMATCH'
  before = results['0']['min_ms']
  after = results['1']['min_ms']
  speedup = after.zero? ? Float::INFINITY : before / after
  row = ['t51_cell_n20000_reps100', before, after, speedup, parity]
  File.open(out_path, 'w') do |f|
    f.puts 'workload,before_ms,after_ms,speedup,parity'
    f.puts row.join(',')
  end
  puts row.join(',')
end

if ARGV.first == '--child'
  child(ARGV.fetch(1).to_i)
else
  idx = ARGV.index('--out')
  parent(idx ? ARGV.fetch(idx + 1) : 'bench_r66_t51_kernel.csv', 3)
end
