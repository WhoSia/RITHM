# frozen_string_literal: true

# RITHM-2.11 R66-T53 confirmatory runner: the T52 36-cell design and streams with
# the adaptive estimators E5/E6 evaluated on the same rows, plus
# R66_T53_RESULTS.json. Uses the T51 kernel when the cdylib is built;
# RITHM_KERNELS=0 forces the pure-Ruby T50 simulator fallback.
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
module R66T53Study
  OUT = File.join(__dir__, 'R66_T53_RESULTS.json')
  module_function
  def rho_rational(rho)
    Rational(rho.to_s)
  end
  def simulate(world, groups, rho, reps, reset_n)
    args = { world: world, groups: groups, periods: R66T53Design::PERIODS, rho: rho,
             reps: reps, reset_n: reset_n, seed: R66T53Design::SEED }
    R66T51Kernel.simulate_cell(**args) || R66T50Sim.simulate_cell(**args)
  end
  def rho_sd(rows)
    vals = rows.map { |r| r[2] }.select(&:finite?)
    mean = vals.sum / vals.length
    Math.sqrt(vals.sum { |x| (x - mean)**2 } / (vals.length - 1))
  end
  def score_cell(name, world, m_periods, rho, reset_n)
    groups = m_periods / R66T53Design::PERIODS
    reps = R66T53Design::M_REPS[m_periods]
    rows = simulate(world, groups, rho, reps, reset_n)
    true_cost = R66T50Exact.exact_cost(world, Rational(1), rho_rational(rho))
    miss = (true_cost - R66T50Exact::BASELINE).to_f.abs
    right_release = true_cost < R66T50Exact::BASELINE
    got = R66T50Estimators.decide(rows, name, world)
    cell = { 'world' => name, 'M' => m_periods, 'rho' => rho, 'n' => reset_n, 'reps' => reps,
             'C_full_true' => true_cost.to_s, 'C_full_decimal' => true_cost.to_f,
             'release_is_right' => right_release,
             'rho_sd_sqrtM' => rho_sd(rows) * Math.sqrt(m_periods),
             'O3_E0_disagreements' => got[:o3_disagree] }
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
    cell
  end
  def run
    cells = []
    R66T53Design::RHO_CELLS.each do |name, rhos|
      world = R66T50Exact::WORLDS[name]
      R66T53Design::M_REPS.each_key do |m_periods|
        rhos.each do |rho|
          R66T53Design::RESET_BUDGETS.each do |reset_n|
            cells << score_cell(name, world, m_periods, rho, reset_n)
          end
        end
      end
    end
    result = { seed: R66T53Design::SEED,
               exact: R66T51Design.exact_summary.merge('anchor' => R66T52Design.anchored_summary,
                                                       'adaptive' => R66T53Design.summary),
               design: { M_reps: R66T53Design::M_REPS.to_a, periods: R66T53Design::PERIODS,
                         resets: R66T53Design::RESET_BUDGETS, gate_c: R66T53Design::GATE_C },
               cells: cells }
    write(result)
    cells.each do |c|
      e = %w[E2 E3 E5 E6].map { |k| "#{k}:#{format('%.3f/%.5f', c[k]['p_release'], c[k]['regret'])}" }
      puts "#{c['world']} M=#{c['M']} rho=#{c['rho']} n=#{c['n']} #{e.join(' ')}"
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
R66T53Study.run if $PROGRAM_NAME == __FILE__
