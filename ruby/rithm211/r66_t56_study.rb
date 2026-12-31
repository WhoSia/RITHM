# frozen_string_literal: true

# RITHM-2.11 R66-T56 confirmatory runner: the T55 70-cell frame (seed
# 20261232; 60 T54 cells on the T51 kernel plus ten M = 10000, n = 10000
# probe cells), inherited T50-T55 fields and T56 joint diagnostics, pooled
# boundary and seven E12/E13 arms.
require 'json'
require_relative 'r66_t56_cell'
require_relative 'r66_t56_design'

module R66T56Study
  OUT = File.join(__dir__, 'R66_T56_RESULTS.json')

  module_function

  def run
    cells = R66T56Design.cell_list.map { |a| R66T56Cell.score(*a) }
    exact = R66T51Design.exact_summary.merge(
      'anchor' => R66T52Design.anchored_summary, 'adaptive' => R66T53Design.summary,
      'three_zone' => R66T54Design.summary, 'rho_noise' => R66T55Design.summary,
      'joint_noise' => R66T56Design.summary)
    result = { seed: R66T56Design::SEED, exact: exact, cells: cells }
    write(result)
    cells.each { |c| puts log_line(c) }
    result
  end

  def log_line(c)
    a = c['arms_t56']
    "#{c['world']} M=#{c['M']} rho=#{c['rho']} n=#{c['n']} E3=#{format('%.4f', c['E3']['regret'])} " \
      "E5=#{format('%.4f', c['E5']['regret'])} E12_1.0=#{format('%.4f', a['E12_1.0']['regret'])} " \
      "E13_1.0=#{format('%.4f', a['E13_1.0']['regret'])} pool=#{c['pool']['status']}"
  end

  def write(result)
    lines = ['{', " \"seed\": #{result[:seed]},", " \"exact\": #{JSON.generate(result[:exact])},",
             ' "cells": [']
    result[:cells].each_with_index do |c, i|
      lines << "  #{JSON.generate(c)}#{i == result[:cells].length - 1 ? '' : ','}"
    end
    lines << ' ]' << '}'
    File.write(OUT, lines.join("\n") + "\n")
  end
end
R66T56Study.run if $PROGRAM_NAME == __FILE__
