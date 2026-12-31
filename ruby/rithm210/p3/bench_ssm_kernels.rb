#!/usr/bin/env ruby
# frozen_string_literal: true

# Benchmark the Rust SSM generative kernel against the pure-Ruby path.
# Each workload runs in a fresh Ruby child with RITHM_KERNELS=0 and =1; the parent
# checks an exact result digest across modes and writes
# workload,before_ms,after_ms,speedup,parity.
# Usage: ruby ruby/rithm210/p3/bench_ssm_kernels.rb --out bench.csv
require 'json'
require 'digest'
require 'rbconfig'

HERE = __dir__
WORKLOADS = {
  'ssm_generative_run_10000' => 10_000,
  'ssm_activity_run_10000' => 10_000
}.freeze

def run_workload(name)
  require_relative 'ssm_generative'
  require_relative 'ssm_activity'
  case name
  when 'ssm_generative_run_10000'
    t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    result = Rithm210GenerativeSSM.run(replicates: WORKLOADS[name], seed: 20261104)
    [(Process.clock_gettime(Process::CLOCK_MONOTONIC) - t0) * 1000.0, result]
  when 'ssm_activity_run_10000'
    t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    result = Rithm210GenerativeSSMActivity.run(replicates: WORKLOADS[name], seed: 20261104)
    [(Process.clock_gettime(Process::CLOCK_MONOTONIC) - t0) * 1000.0, result]
  else
    raise ArgumentError, name
  end
end

def child(name, repeats)
  times = []
  digest = nil
  repeats.times do
    elapsed_ms, result = run_workload(name)
    times << elapsed_ms
    digest = Digest::SHA256.hexdigest(JSON.generate(result))
  end
  puts JSON.generate(min_ms: times.min, digest: digest)
end

def parent(out_path, repeats)
  rows = []
  WORKLOADS.each_key do |name|
    results = {}
    %w[0 1].each do |mode|
      env = { 'RITHM_KERNELS' => mode }
      out = IO.popen(env, [RbConfig.ruby, __FILE__, '--child', name, '--repeats', repeats.to_s], &:read)
      results[mode] = JSON.parse(out.lines.last)
    end
    parity = results['0']['digest'] == results['1']['digest'] ? 'exact' : 'MISMATCH'
    before = results['0']['min_ms']
    after = results['1']['min_ms']
    rows << [name, before, after, after.zero? ? Float::INFINITY : before / after, parity]
  end
  lines = ['workload,before_ms,after_ms,speedup,parity']
  rows.each do |name, before, after, speedup, parity|
    lines << format('%s,%.3f,%.3f,%.2f,%s', name, before, after, speedup, parity)
  end
  File.write(out_path, lines.join("\n") + "\n")
  puts lines
end

if ARGV.first == '--child'
  child(ARGV[1], Integer(ARGV[ARGV.index('--repeats') + 1] || '1'))
else
  out = ARGV[ARGV.index('--out') + 1] if ARGV.include?('--out')
  abort '--out is required' unless out
  repeats = ARGV.include?('--repeats') ? Integer(ARGV[ARGV.index('--repeats') + 1]) : 1
  parent(out, repeats)
end
