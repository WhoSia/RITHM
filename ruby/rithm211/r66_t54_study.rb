# frozen_string_literal: true
# RITHM-2.11 R66-T54 confirmatory runner: the continuous rho scan on the T51/T52
# streams (seed 20261232) with the inherited T53 fields and the new T54 fields
# (band, E7 grid, E8, E9, c_n comparison) and R66_T54_RESULTS.json. The T51
# kernel is used when built (RITHM_KERNELS=0 forces pure Ruby); rho = 1.0 is
# outside the kernel guard, so those six cells always use the pure-Ruby T50 simulator.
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
require_relative 'r66_t54_estimators'
module R66T54Study
  OUT = File.join(__dir__, 'R66_T54_RESULTS.json')
  module_function
  def simulate(world, groups, rho, reps, reset_n)
    args = { world: world, groups: groups, periods: R66T54Design::PERIODS, rho: rho,
             reps: reps, reset_n: reset_n, seed: R66T54Design::SEED }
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
    groups = m_periods / R66T54Design::PERIODS
    reps = R66T54Design::M_REPS[m_periods]
    rows = simulate(world, groups, rho, reps, reset_n)
    true_cost = R66T54Design.true_cost_for(world, rho)
    miss = (true_cost - R66T50Exact::BASELINE).to_f.abs
    right_release = true_cost < R66T50Exact::BASELINE
    got = R66T50Estimators.decide(rows, name, world)
    cell = { 'world' => name, 'M' => m_periods, 'rho' => rho, 'n' => reset_n, 'reps' => reps,
             'C_full_true' => true_cost.to_s, 'C_full_decimal' => true_cost.to_f,
             'release_is_right' => right_release,
             'rho_sd_sqrtM' => rho_sd(rows) * Math.sqrt(m_periods),
             'O3_E0_disagreements' => got[:o3_disagree] }
    inherited_fields(cell, rows, got, right_release, miss, name, m_periods, rho, reset_n)
    cell.merge!(R66T54Estimators.analyze(rows, right_release, miss, reset_n))
    cell
  end
  def run
    cells = []
    R66T54Design::RHO_CELLS.each do |name, rhos|
      world = R66T50Exact::WORLDS[name]
      R66T54Design::M_REPS.each_key do |m_periods|
        rhos.each do |rho|
          R66T54Design::RESET_BUDGETS.each do |reset_n|
            cells << score_cell(name, world, m_periods, rho, reset_n)
          end
        end
      end
    end
    result = { seed: R66T54Design::SEED,
               exact: R66T51Design.exact_summary.merge('anchor' => R66T52Design.anchored_summary,
                                                       'adaptive' => R66T53Design.summary,
                                                       'three_zone' => R66T54Design.summary),
               cells: cells }
    write(result)
    cells.each do |c|
      e = %w[E0 E2 E3 E5].map { |k| "#{k}:#{format('%.4f', c[k]['regret'])}" }
      puts "#{c['world']} M=#{c['M']} rho=#{c['rho']} n=#{c['n']} #{e.join(' ')} band_w=#{format('%.4f', c['band']['w_lip_mean'])}"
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
R66T54Study.run if $PROGRAM_NAME == __FILE__
