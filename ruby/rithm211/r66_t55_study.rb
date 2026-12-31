# frozen_string_literal: true
# RITHM-2.11 R66-T55 confirmatory runner: the 60 inherited T54 cells on the
# public T51/T52 streams (seed 20261232) plus the ten M = 10000, n = 10000 probe
# cells, the inherited T50-T53 fields and the nine T55 rho_hat-noise arms.
# The T51 kernel serves n in {200, 2000, 20000}; the n = 10000 probe cells and
# rho = 1.0 (outside the kernel guard) use the pure-Ruby T50 simulator.
require 'json'
require_relative 'r66_t50_exact'
require_relative 'r66_t50_estimators'
require_relative 'r66_t50_sim'
require_relative 'r66_t51_diagnostics'
require_relative 'r66_t51_kernel'
require_relative 'r66_t52_design'
require_relative 'r66_t52_estimators'
require_relative 'r66_t53_design'
require_relative 'r66_t53_estimators'
require_relative 'r66_t54_design'
require_relative 'r66_t55_design'
require_relative 'r66_t55_estimators'
module R66T55Study
  OUT = File.join(__dir__, 'R66_T55_RESULTS.json')
  module_function
  def simulate(world, groups, rho, reps, reset_n)
    args = { world: world, groups: groups, periods: R66T55Design::PERIODS, rho: rho,
             reps: reps, reset_n: reset_n, seed: R66T55Design::SEED }
    R66T51Kernel.simulate_cell(**args) || R66T50Sim.simulate_cell(**args)
  end
  def rho_sd(rows)
    vals = rows.map { |r| r[2] }.select(&:finite?)
    mean = vals.sum / vals.length
    Math.sqrt(vals.sum { |x| (x - mean)**2 } / (vals.length - 1))
  end
  def inherited_fields(cell, rows, got, right_release, miss, name, m_periods, rho, reset_n)
    %i[E0 E1 E2 O1 O2].each do |k|
      cell[k.to_s] = R66T50Estimators.summarize(got[:decisions][k], got[:projected][k],
                                                right_release, miss)
    end
    cell['diag'] = R66T51Diagnostics.summarize(rows, reset_n, R66T51Design::VAR_COEFF[name])
    t52 = R66T52Estimators.analyze(rows, got, right_release, miss, rho)
    cell['E3'] = t52['E3']
    cell['E4'] = t52['E4']
    cell['branch'] = t52['branch']
    cell['threshold'] = R66T52Estimators.threshold_summary(rows) if name == 'H' && m_periods == 10_000
    t53 = R66T53Estimators.analyze(rows, right_release, miss, reset_n)
    cell['E5'] = t53['E5']
    cell['E6'] = t53['E6']
    cell['t53'] = t53['t53']
  end
  def score_cell(name, world, m_periods, rho, reset_n)
    reps = R66T55Design::M_REPS[m_periods]
    rows = simulate(world, m_periods / R66T55Design::PERIODS, rho, reps, reset_n)
    true_cost = R66T55Design.true_cost_for(world, rho)
    miss = (true_cost - R66T50Exact::BASELINE).to_f.abs
    right_release = true_cost < R66T50Exact::BASELINE
    got = R66T50Estimators.decide(rows, name, world)
    cell = { 'world' => name, 'M' => m_periods, 'rho' => rho, 'n' => reset_n, 'reps' => reps,
             'C_full_true' => true_cost.to_s, 'C_full_decimal' => true_cost.to_f,
             'release_is_right' => right_release,
             'rho_sd_sqrtM' => rho_sd(rows) * Math.sqrt(m_periods),
             'O3_E0_disagreements' => got[:o3_disagree] }
    inherited_fields(cell, rows, got, right_release, miss, name, m_periods, rho, reset_n)
    cell.merge!(R66T55Estimators.analyze(rows, right_release, miss, reset_n))
    cell
  end
  def run
    cells = R66T55Design.cell_list.map do |name, m_periods, rho, reset_n|
      score_cell(name, R66T50Exact::WORLDS[name], m_periods, rho, reset_n)
    end
    result = { seed: R66T55Design::SEED,
               exact: R66T51Design.exact_summary.merge('anchor' => R66T52Design.anchored_summary,
                                                       'adaptive' => R66T53Design.summary,
                                                       'three_zone' => R66T54Design.summary,
                                                       'rho_noise' => R66T55Design.summary),
               cells: cells }
    write(result)
    cells.each do |c|
      e = %w[E0 E2 E3 E5].map { |k| "#{k}:#{format('%.4f', c[k]['regret'])}" }
      puts "#{c['world']} M=#{c['M']} rho=#{c['rho']} n=#{c['n']} #{e.join(' ')} " \
           "c_emp=#{format('%.3f', c['rho_stats']['c_emp'])}"
    end
    result
  end
  def write(result)
    lines = ['{', " \"seed\": #{result[:seed]},", " \"exact\": #{JSON.generate(result[:exact])},"]
    lines << ' "cells": ['
    result[:cells].each_with_index do |c, i|
      lines << "  #{JSON.generate(c)}#{i == result[:cells].length - 1 ? '' : ','}"
    end
    lines << ' ]'
    lines << '}'
    File.write(OUT, lines.join("\n") + "\n")
  end
end
R66T55Study.run if $PROGRAM_NAME == __FILE__
