//! RITHM-2.11 R66-T50 baseline/reset simulator kernel.
//!
//! Mirrors `ruby/rithm211/r66_t50_sim.rb` exactly: the same Ruby
//! `Random.new(seed)` MT19937 stream, draw order and floating-point summation
//! order. Returns `[m1_hat, m2_hat, rho_hat, u_hat]` per replicate; the Ruby
//! module remains the fallback when the cdylib is absent or `RITHM_KERNELS=0`.

use crate::mt19937::RubyMt19937;

const S: f64 = 0.1;
const QB: f64 = 0.3;

#[allow(clippy::too_many_arguments)]
pub fn simulate_cell(seed: u32, groups: usize, periods: usize, rho: f64, w1: f64,
                     qs: [f64; 2], reps: usize, reset_n: usize) -> Vec<[f64; 4]> {
    let mut rng = RubyMt19937::new(seed);
    let n_act = 2 * groups;
    let mut out = Vec::with_capacity(reps);
    for _ in 0..reps {
        let mut route: Vec<u8> = (0..n_act).map(|_| u8::from(rng.rand_float() < 0.5)).collect();
        let mut z: Vec<usize> = (0..groups).map(|_| if rng.rand_float() < w1 { 0 } else { 1 }).collect();
        let mut q: Vec<f64> = z.iter().map(|&zz| qs[zz]).collect();
        let mut on_a = vec![vec![0u8; n_act]; periods + 2];
        let mut gate = vec![vec![false; n_act]; periods + 2];
        for t in 0..(periods + 2) {
            on_a[t].copy_from_slice(&route);
            let sw: Vec<bool> = (0..n_act).map(|_| rng.rand_float() < S).collect();
            for k in 0..n_act {
                let p_gate = if route[k] == 1 { q[k / 2] - S } else { QB - S } / (1.0 - S);
                gate[t][k] = !sw[k] && rng.rand_float() < p_gate;
            }
            for k in 0..n_act { if sw[k] { route[k] ^= 1; } }
            let stay: Vec<bool> = (0..groups).map(|_| rng.rand_float() < rho).collect();
            let redraw: Vec<usize> = (0..groups).map(|_| if rng.rand_float() < w1 { 0 } else { 1 }).collect();
            for g in 0..groups {
                if !stay[g] { z[g] = redraw[g]; }
                q[g] = qs[z[g]];
            }
        }
        let (mut m1_sum, mut m1_n) = (0.0f64, 0usize);
        let (mut prod_sum, mut r0_sum, mut r1_sum, mut both_n) = (0.0f64, 0.0f64, 0.0f64, 0usize);
        let (mut lag_prod, mut lag_g0, mut lag_g1, mut lag_n) = (0.0f64, 0.0f64, 0.0f64, 0usize);
        for t in 0..periods {
            for k in 0..n_act {
                if on_a[t][k] == 1 { m1_sum += if gate[t][k] { 1.0 } else { 0.0 }; m1_n += 1; }
            }
            for g in 0..groups {
                let (a, b) = (2 * g, 2 * g + 1);
                if on_a[t][a] == 1 && on_a[t][b] == 1 {
                    let r0 = if gate[t][a] { 1.0 } else { 0.0 };
                    let r1 = if gate[t][b] { 1.0 } else { 0.0 };
                    prod_sum += r0 * r1; r0_sum += r0; r1_sum += r1; both_n += 1;
                }
            }
            for k in 0..n_act {
                if on_a[t][k] == 1 && on_a[t + 1][k] == 1 && on_a[t + 2][k] == 1 {
                    let x0 = if gate[t][k] { 1.0 } else { 0.0 };
                    let x1 = if gate[t + 1][k] { 1.0 } else { 0.0 };
                    lag_prod += x0 * x1; lag_g0 += x0; lag_g1 += x1; lag_n += 1;
                }
            }
        }
        let m1 = m1_sum / m1_n as f64 + S;
        let m2 = prod_sum / both_n as f64 + 2.0 * S * m1 - S * S;
        let v_hat = prod_sum / both_n as f64 - (r0_sum / both_n as f64) * (r1_sum / both_n as f64);
        let denom = if lag_n > 0 { lag_n as f64 } else { 1.0 };
        let l_hat = lag_prod / denom - (lag_g0 / denom) * (lag_g1 / denom);
        let oms = 1.0 - S;
        let rho_hat = if v_hat > 0.0 { oms * oms * l_hat / v_hat } else { f64::NAN };
        let mut sw_total: i64 = 0;
        for _ in 0..reset_n {
            let qq = if rng.rand_float() < w1 { qs[0] } else { qs[1] };
            let p_sw = S / qq;
            for _ in 0..2 { if rng.rand_float() < p_sw { sw_total += 1; } }
        }
        let u_hat = (sw_total as f64 / (2.0 * reset_n as f64)) / S;
        out.push([m1, m2, rho_hat, u_hat]);
    }
    out
}

/// Writes `4 * reps` doubles: per replicate `[m1_hat, m2_hat, rho_hat, u_hat]`.
/// Returns 0 on success, -1 for invalid arguments or a null output pointer.
/// # Safety
/// `out` must point to `4 * reps` writable doubles.
#[no_mangle]
pub unsafe extern "C" fn rithm_t50_cell(seed: u32, groups: i64, periods: i64, q1: f64, q2: f64,
        w1: f64, rho: f64, reps: i64, reset_n: i64, out: *mut f64) -> i32 {
    let valid = !out.is_null() && (1..=1_000_000).contains(&groups) && (2..=10_000).contains(&periods)
        && (1..=1_000_000).contains(&reps) && (1..=10_000_000).contains(&reset_n) && q1 > 0.0
        && q1 <= 1.0 && q2 >= q1 && q2 <= 1.0 && w1 > 0.0 && w1 < 1.0 && (0.0..1.0).contains(&rho);
    if !valid { return -1; }
    let rows = simulate_cell(seed, groups as usize, periods as usize, rho, w1, [q1, q2],
                             reps as usize, reset_n as usize);
    let mut flat = Vec::with_capacity(rows.len() * 4);
    for row in &rows { flat.extend_from_slice(row); }
    unsafe { std::slice::from_raw_parts_mut(out, flat.len()) }.copy_from_slice(&flat);
    0
}
