# frozen_string_literal: true

# RITHM-2.11 R66-T50 confirmatory runner: 12 cells (worlds H/K, M, rho), five
# estimators E0/E1/E2/O1/O2 plus the O3 oracle check, and R66_T50_RESULTS.json.
# Uses the Rust kernel when the cdylib is built; RITHM_KERNELS=0 forces the
# pure-Ruby fallback r66_t50_sim.rb (exact same results by construction).
require 'json'
require_relative 'r66_t50_exact'
require_relative 'r66_t50_estimators'
require_relative 'r66_t50_sim'
require_relative 'r66_t50_kernel'
module R66T50Study
  SEED = 20261232
  PERIODS = 40
  RESET_N = 2000
  M_REPS = { 2000 => 600, 10_000 => 300 }.freeze
  RHO_CELLS = { 'H' => [0.0, 0.25, 0.5, 0.9], 'K' => [0.0, 0.5] }.freeze
  OUT = File.join(__dir__, 'R66_T50_RESULTS.json')
  module_function
  def rho_rational(rho)
    Rational(rho.to_s)
  end
  def exact_costs
    out = { 'rho_star_H' => R66T50Estimators::RHO_STAR_H, 'worlds' => {} }
    R66T50Exact::WORLDS.each do |name, world|
      m1, m2, u = R66T50Exact.moments(world)
      cf = {}
      RHO_CELLS[name].each do |rho|
        cf[rho.to_s] = R66T50Exact.exact_cost(world, Rational(1), rho_rational(rho)).to_s
      end
      bl = R66T50Exact.boundary_law(Rational(2, 5), Rational(19, 100))
      out['worlds'][name] = {
        'law' => world.map { |q, w| [q.to_s, w.to_s] }, 'm1' => m1.to_s, 'm2' => m2.to_s,
        'u' => u.to_s, 'C_full' => cf, 'boundary_from_m1m2' => bl.map { |q, w| [q.to_s, w.to_s] }
      }
    end
    out
  end
  def simulate(world, groups, rho, reps)
    args = { world: world, groups: groups, periods: PERIODS, rho: rho, reps: reps,
             reset_n: RESET_N, seed: SEED }
    R66T50Kernel.simulate_cell(**args) || R66T50Sim.simulate_cell(**args)
  end
  def rho_sd(rows)
    vals = rows.map { |r| r[2] }.select(&:finite?)
    mean = vals.sum / vals.length
    Math.sqrt(vals.sum { |x| (x - mean)**2 } / (vals.length - 1))
  end
  def score_cell(name, world, m_periods, rho)
    groups = m_periods / PERIODS
    reps = M_REPS[m_periods]
    rows = simulate(world, groups, rho, reps)
    true_cost = R66T50Exact.exact_cost(world, Rational(1), rho_rational(rho))
    miss = (true_cost - R66T50Exact::BASELINE).to_f.abs
    right_release = true_cost < R66T50Exact::BASELINE
    got = R66T50Estimators.decide(rows, name, world)
    cell = { 'world' => name, 'M' => m_periods, 'rho' => rho, 'reps' => reps,
             'C_full_true' => true_cost.to_s, 'C_full_decimal' => true_cost.to_f,
             'release_is_right' => right_release,
             'rho_sd_sqrtM' => rho_sd(rows) * Math.sqrt(m_periods),
             'O3_E0_disagreements' => got[:o3_disagree] }
    %i[E0 E1 E2 O1 O2].each do |k|
      cell[k.to_s] = R66T50Estimators.summarize(got[:decisions][k], got[:projected][k],
                                                right_release, miss)
    end
    cell
  end
  def run
    cells = []
    RHO_CELLS.each do |name, rhos|
      world = R66T50Exact::WORLDS[name]
      M_REPS.each_key do |m_periods|
        rhos.each { |rho| cells << score_cell(name, world, m_periods, rho) }
      end
    end
    result = { seed: SEED, design: { M_reps: M_REPS.to_a, periods: PERIODS, resets: RESET_N },
               exact: exact_costs, cells: cells }
    write(result)
    cells.each do |c|
      e = %w[E0 E1 E2 O1 O2].map { |k| "#{k}:#{format('%.3f/%.5f', c[k]['p_release'], c[k]['regret'])}" }
      puts "#{c['world']} M=#{c['M']} rho=#{c['rho']} #{e.join(' ')}"
    end
    result
  end
  def write(result)
    lines = ['{', " \"seed\": #{result[:seed]},", " \"exact\": #{JSON.generate(result[:exact])},"]
    lines << " \"design\": #{JSON.generate(result[:design])},"
    lines << ' "cells": ['
    result[:cells].each_with_index do |c, i|
      lines << "  #{JSON.generate(c)}#{i == result[:cells].length - 1 ? '' : ','}"
    end
    lines << ' ]'
    lines << '}'
    File.write(OUT, lines.join("\n") + "\n")
  end
end
R66T50Study.run if $PROGRAM_NAME == __FILE__