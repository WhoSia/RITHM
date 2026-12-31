# frozen_string_literal: true

# RITHM-2.11 R66-T50 pure-Ruby (fallback + parity reference) baseline/reset
# simulator. Mirrors the T49 simulate_baseline/reset_u distributions with a
# native Ruby MT19937 stream (Random.new(seed)); the Rust kernel must reproduce
# this exact draw order and the same floating-point summation order.
require_relative 'r66_t50_exact'

module R66T50Sim
  S, QB = R66T50Exact::S_F, R66T50Exact::QB_F
  PERIODS = 40
  RESET_N = 2000

  module_function

  def simulate_cell(world:, groups:, periods: PERIODS, rho:, reps:, reset_n: RESET_N, seed:)
    qs = world.map { |q, _| q.to_f }
    w1 = world[0][1].to_f
    rng = Random.new(seed)
    Array.new(reps) { simulate_one(rng, qs, w1, groups, periods, rho, reset_n) }
  end

  def simulate_one(rng, qs, w1, groups, periods, rho, reset_n)
    n_act = 2 * groups
    route = Array.new(n_act) { rng.rand < 0.5 ? 1 : 0 }
    z = Array.new(groups) { rng.rand < w1 ? 0 : 1 }
    q = Array.new(groups) { |g| qs[z[g]] }
    on_a = Array.new(periods + 2)
    gate = Array.new(periods + 2)
    (periods + 2).times do |t|
      on_a[t] = route.dup
      sw = Array.new(n_act) { rng.rand < S }
      gt = Array.new(n_act)
      n_act.times do |k|
        p_gate = (route[k] == 1 ? q[k / 2] - S : QB - S) / (1.0 - S)
        gt[k] = !sw[k] && rng.rand < p_gate
      end
      gate[t] = gt
      n_act.times { |k| route[k] ^= 1 if sw[k] }
      stay = Array.new(groups) { rng.rand < rho }
      redraw = Array.new(groups) { rng.rand < w1 ? 0 : 1 }
      groups.times do |g|
        z[g] = redraw[g] unless stay[g]
        q[g] = qs[z[g]]
      end
    end
    m1_sum = 0.0
    m1_n = 0
    prod_sum = 0.0
    r0_sum = 0.0
    r1_sum = 0.0
    both_n = 0
    lag_prod = 0.0
    lag_g0 = 0.0
    lag_g1 = 0.0
    lag_n = 0
    periods.times do |t|
      n_act.times do |k|
        next unless on_a[t][k] == 1
        m1_sum += gate[t][k] ? 1.0 : 0.0
        m1_n += 1
      end
      groups.times do |g|
        a = 2 * g
        b = a + 1
        next unless on_a[t][a] == 1 && on_a[t][b] == 1
        r0 = gate[t][a] ? 1.0 : 0.0
        r1 = gate[t][b] ? 1.0 : 0.0
        prod_sum += r0 * r1
        r0_sum += r0
        r1_sum += r1
        both_n += 1
      end
      n_act.times do |k|
        next unless on_a[t][k] == 1 && on_a[t + 1][k] == 1 && on_a[t + 2][k] == 1
        x0 = gate[t][k] ? 1.0 : 0.0
        x1 = gate[t + 1][k] ? 1.0 : 0.0
        lag_prod += x0 * x1
        lag_g0 += x0
        lag_g1 += x1
        lag_n += 1
      end
    end
    m1 = m1_sum / m1_n + S
    m2 = prod_sum / both_n + 2.0 * S * m1 - S * S
    v_hat = prod_sum / both_n - (r0_sum / both_n) * (r1_sum / both_n)
    denom = lag_n.positive? ? lag_n : 1
    l_hat = lag_prod / denom - (lag_g0 / denom) * (lag_g1 / denom)
    oms = 1.0 - S
    rho_hat = v_hat > 0.0 ? oms * oms * l_hat / v_hat : Float::NAN
    sw_total = 0
    reset_n.times do
      qq = qs[rng.rand < w1 ? 0 : 1]
      p_sw = S / qq
      2.times { sw_total += 1 if rng.rand < p_sw }
    end
    u_hat = (sw_total / (2.0 * reset_n)) / S
    [m1, m2, rho_hat, u_hat]
  end
end
