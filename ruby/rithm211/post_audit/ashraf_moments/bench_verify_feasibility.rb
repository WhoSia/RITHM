# frozen_string_literal: true

# Timing harness for the Ruby verify_feasibility port: mean wall time of one
# in-process summary call over N = 100 runs (Python compared in the receipt
# with the same N through exec of verify_feasibility.py).
require_relative 'verify_feasibility'

n = Integer(ENV.fetch('N', '100'))
t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
n.times { VerifyFeasibility.summary }
dt = Process.clock_gettime(Process::CLOCK_MONOTONIC) - t0
puts format('ruby verify_feasibility n=%d total=%.3f ms mean=%.4f ms',
            n, dt * 1000.0, dt * 1000.0 / n)
