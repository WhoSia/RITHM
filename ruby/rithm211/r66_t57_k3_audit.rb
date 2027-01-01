# frozen_string_literal: true

# RITHM-2.11 R66-T57 re-analysis of the stored T56 arms under a recalibrated
# rho = 1/4 kill bound. The original T56 K3 is referenced to E3: an arm is
# killed when its 1/4 regret exceeds E3 + 0.15 (E5 - E3) at any n in
# {2000, 10000, 20000}. K3' references the same 15% gap to the oracle boundary
# rule E0: killed when regret(1/4) > E0 + 0.15 max(0, E5 - E0) at any n.
# K1, K2, the 1/2 E5 condition and K5 are read unchanged from the same JSON.
require 'json'

module R66T57K3Audit
  GAP = 0.15
  NS = [2000, 10_000, 20_000].freeze
  T56_PATH = File.join(__dir__, 'R66_T56_RESULTS.json')

  module_function

  def load_cells
    JSON.parse(File.read(T56_PATH))['cells']
  end

  def index(cells)
    cells.to_h { |c| [[c['world'], c['M'], c['rho'], c['n']], c] }
  end

  def bound_original(c)
    e3 = c['E3']['regret']
    e3 + GAP * (c['E5']['regret'] - e3)
  end

  def bound_recalibrated(c)
    e0 = c['E0']['regret']
    e0 + GAP * [c['E5']['regret'] - e0, 0.0].max
  end

  def arm_checks(idx, cells, arm)
    quarter = NS.map { |n| idx.fetch(['H', 10_000, 0.25, n]) }
    half = NS.map { |n| idx.fetch(['H', 10_000, 0.5, n]) }
    c38 = idx.fetch(['H', 10_000, 0.375, 2000])
    k1 = cells.select { |c| c['n'] == 200 }.all? do |c|
      (c['arms_t56'][arm]['p_release'] - c['E2']['p_release']).abs < 1e-12
    end
    k2 = cells.select { |c| c['world'] == 'K' && c['n'] >= 2000 }.all? do |c|
      c['arms_t56'][arm]['p_release'].zero? && c['arms_t56'][arm]['regret'].zero?
    end
    { 'k1' => k1, 'k2' => k2,
      'quarter_original' => quarter.map { |c| c['arms_t56'][arm]['regret'] <= bound_original(c) },
      'quarter_recalibrated' => quarter.map { |c| c['arms_t56'][arm]['regret'] <= bound_recalibrated(c) },
      'half_e5' => half.map { |c| c['arms_t56'][arm]['regret'] <= c['E5']['regret'] },
      'k5' => c38['arms_t56'][arm]['regret'] <= [c38['E2']['regret'], c38['E5']['regret']].max }
  end

  def survives(check, key)
    check['k1'] && check['k2'] && check['k5'] && check['half_e5'].all? && check[key].all?
  end

  def audit(cells)
    idx = index(cells)
    arms = cells.find { |c| c['world'] == 'H' && c['M'] == 10_000 && c['n'] == 2000 }['arms_t56'].keys
    quarter = NS.map { |n| idx.fetch(['H', 10_000, 0.25, n]) }
    per = arms.to_h do |arm|
      chk = arm_checks(idx, cells, arm)
      [arm, chk.merge('survives_original' => survives(chk, 'quarter_original'),
                      'survives_recalibrated' => survives(chk, 'quarter_recalibrated'))]
    end
    { 'gap_fraction' => GAP,
      'quarter_bounds' => NS.to_h do |n|
        c = idx.fetch(['H', 10_000, 0.25, n])
        [n.to_s, { 'original' => bound_original(c), 'recalibrated' => bound_recalibrated(c),
                   'E0' => c['E0']['regret'], 'E3' => c['E3']['regret'], 'E5' => c['E5']['regret'] }]
      end,
      'e0_passes_original_k3' => quarter.all? { |c| c['E0']['regret'] <= bound_original(c) },
      'arms' => per,
      'survivors_original' => per.select { |_, v| v['survives_original'] }.keys,
      'survivors_recalibrated' => per.select { |_, v| v['survives_recalibrated'] }.keys }
  end
end
