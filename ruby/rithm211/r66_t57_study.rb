# frozen_string_literal: true

# RITHM-2.11 R66-T57 confirmatory runner: the T56 70-cell frame (seed 20261232)
# re-simulated on the same stream, all inherited T50-T56 cell fields, the T57
# threshold-bias diagnostics, pooled three-moment boundary, five arms and the
# K3' re-analysis of the stored T56 arms.
require 'json'
require_relative 'r66_t57_cell'
require_relative 'r66_t57_design'
require_relative 'r66_t57_k3_audit'

module R66T57Study
  OUT = File.join(__dir__, 'R66_T57_RESULTS.json')

  module_function

  def run
    cells = R66T57Design.cell_list.map { |a| R66T57Cell.score(*a) }
    exact = R66T56Design.summary.merge('threshold_bias' => R66T57Design.summary)
    result = { seed: R66T57Design::SEED, 'k3_audit' => R66T57K3Audit.audit(R66T57K3Audit.load_cells),
               exact: exact, cells: cells }
    write(result)
    cells.each { |c| puts log_line(c) }
    result
  end

  def log_line(c)
    a = c['arms_t57']
    b = c['bias57']
    "#{c['world']} rho=#{c['rho']} n=#{c['n']} b3=#{fmt(b['b3'])} b5=#{fmt(b['b5'])} " \
      "E12_1.0=#{format('%.4f', c['arms_t56']['E12_1.0']['regret'])} " \
      "E14_1.0=#{format('%.4f', a['E14_1.0']['regret'])} E15=#{format('%.4f', a['E15']['regret'])}"
  end

  def fmt(v)
    v.nil? ? 'nil' : format('%.4f', v)
  end

  def write(result)
    lines = ['{', " \"seed\": #{result[:seed]},", " \"k3_audit\": #{JSON.generate(result['k3_audit'])},",
             " \"exact\": #{JSON.generate(result[:exact])},", ' "cells": [']
    result[:cells].each_with_index do |c, i|
      lines << "  #{JSON.generate(c)}#{i == result[:cells].length - 1 ? '' : ','}"
    end
    lines << ' ]' << '}'
    File.write(OUT, lines.join("\n") + "\n")
  end
end
R66T57Study.run if $PROGRAM_NAME == __FILE__
