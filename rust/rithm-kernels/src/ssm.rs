//! Std-only kernel for the RITHM-2.10 generative SSM simulation
//! (`ruby/rithm210/p3/ssm_generative.rb`, `ssm_activity.rb`).
//!
//! Mirrors `Rithm210GenerativeSSM.run` and `Rithm210GenerativeSSMActivity.run`
//! exactly for seed <= u32::MAX: the same Ruby Random MT19937 stream, the same
//! f64 operation order, and Ruby Array#sum's Kahan-Babuska compensated sum.
//! The original Ruby implementation remains the fallback when the cdylib is
//! absent or `RITHM_KERNELS=0`.

use crate::mt19937::RubyMt19937;

pub const PERIODS: usize = 40;
const MAX_HISTORY: usize = 64;
const METRIC_COUNT: usize = 6;
const ACTIVITY_FIELDS: usize = 5;
const CELLS: usize = 6;

#[derive(Clone, Copy)]
struct History {
    a: [f64; MAX_HISTORY],
    b: [f64; MAX_HISTORY],
    pair: [f64; MAX_HISTORY],
    na: usize,
    nb: usize,
    np: usize,
}

impl Default for History {
    fn default() -> Self {
        Self {
            a: [0.0; MAX_HISTORY],
            b: [0.0; MAX_HISTORY],
            pair: [0.0; MAX_HISTORY],
            na: 0,
            nb: 0,
            np: 0,
        }
    }
}

type ActivityCounts = [[i64; ACTIVITY_FIELDS]; 2];

fn informed_for(treatment: i32) -> [bool; 6] {
    match treatment {
        1 => [false; 6],
        2 => [true, true, true, false, false, false],
        _ => [true; 6],
    }
}

fn choose(rng: &mut RubyMt19937, hist: &History, informed: bool, q: usize) -> u8 {
    if hist.na == 0 && hist.nb == 0 {
        return rng.rand_int(2) as u8;
    }
    let mut advantage = 0.0;
    if informed {
        for _ in 0..q {
            let idx = rng.limited_rand((hist.np - 1) as u32) as usize;
            advantage += hist.pair[idx];
        }
    } else {
        if hist.na == 0 || hist.nb == 0 {
            return rng.rand_int(2) as u8;
        }
        for _ in 0..q {
            let ia = rng.limited_rand((hist.na - 1) as u32) as usize;
            let ib = rng.limited_rand((hist.nb - 1) as u32) as usize;
            advantage += hist.a[ia] - hist.b[ib];
        }
    }
    if advantage > 0.0 {
        1
    } else if advantage < 0.0 {
        0
    } else {
        rng.rand_int(2) as u8
    }
}

/// Ruby Array#sum's Kahan-Babuska sum for a sequence of finite floats.
fn kb_sum_iter<I: Iterator<Item = f64>>(iter: I) -> f64 {
    let mut f = 0.0;
    let mut c = 0.0;
    for x in iter {
        let t = f + x;
        if f.abs() >= x.abs() {
            c += (f - t) + x;
        } else {
            c += (x - t) + f;
        }
        f = t;
    }
    f + c
}

#[allow(clippy::needless_range_loop, clippy::too_many_arguments)]
fn simulate_one(
    rng: &mut RubyMt19937,
    treatment: i32,
    model: u8,
    activity: bool,
) -> ([f64; METRIC_COUNT], ActivityCounts) {
    let informed = informed_for(treatment);
    let mut sizes = [5usize; 6];
    if model == 1 {
        for size in &mut sizes {
            *size = rng.rand_1_to_9() as usize;
        }
    }
    let mut histories = [History::default(); 6];
    let mut cost = [0.0f64; PERIODS];
    let mut count = [0i32; PERIODS];
    let mut activity_stats: ActivityCounts = [[0; ACTIVITY_FIELDS]; 2];
    let mut actions_last = [0u8; 6];
    let mut n_last = 0i32;
    for index in 0..PERIODS {
        let mut actions = [0u8; 6];
        for (i, action) in actions.iter_mut().enumerate() {
            *action = choose(rng, &histories[i], informed[i], sizes[i]);
        }
        let n: i32 = actions.iter().map(|&a| a as i32).sum();
        cost[index] = ((n * n + 2 * (6 - n) * (6 - n)) as f64) / 6.0;
        count[index] = n;
        if activity && index > 0 && n_last == 4 {
            let epoch = if index <= 10 {
                Some(0)
            } else if index >= 30 {
                Some(1)
            } else {
                None
            };
            if let Some(e) = epoch {
                let cell = &mut activity_stats[e];
                cell[0] += 1;
                if actions == actions_last {
                    cell[1] += 1;
                }
                let up = (0..6)
                    .filter(|&i| actions_last[i] == 0 && actions[i] == 1)
                    .count() as i64;
                let down = (0..6)
                    .filter(|&i| actions_last[i] == 1 && actions[i] == 0)
                    .count() as i64;
                cell[3] += up + down;
                if up == down && up > 0 {
                    cell[4] += 1;
                }
                cell[2] += 3 * i64::from((n - 4).pow(2));
            }
        }
        actions_last = actions;
        n_last = n;
        for i in 0..6 {
            let value = 6.0 + 10.0 * rng.rand_float();
            let n_other = n - i32::from(actions[i]);
            let a_profit = value - f64::from(n_other + 1);
            let b_profit = value - 2.0 * f64::from(6 - n_other);
            let h = &mut histories[i];
            if informed[i] {
                h.pair[h.np] = a_profit - b_profit;
                h.np += 1;
            }
            if actions[i] == 1 {
                h.a[h.na] = a_profit;
                h.na += 1;
            } else {
                h.b[h.nb] = b_profit;
                h.nb += 1;
            }
        }
    }
    let metrics = [
        kb_sum_iter(cost[..10].iter().copied()) / 10.0,
        kb_sum_iter(cost[30..].iter().copied()) / 10.0,
        f64::from(count[..10].iter().sum::<i32>()) / 10.0,
        f64::from(count[30..].iter().sum::<i32>()) / 10.0,
        kb_sum_iter(cost.iter().copied()) / PERIODS as f64,
        f64::from(count.iter().sum::<i32>()) / PERIODS as f64,
    ];
    (metrics, activity_stats)
}

/// Statistics for six cells (ssm5_1..ssm5_3, ssm1_9_1..ssm1_9_3):
/// per cell, metrics [cost_early, cost_late, a_early, a_late, cost_all, a_all]
/// each as (mean, sd).
pub fn run_stats(replicates: usize, seed: u32) -> Vec<f64> {
    let mut rng = RubyMt19937::new(seed);
    let mut out = Vec::with_capacity(CELLS * METRIC_COUNT * 2);
    for model in 0..2u8 {
        for treatment in 1..=3i32 {
            let mut rows: Vec<[f64; METRIC_COUNT]> = Vec::with_capacity(replicates);
            for _ in 0..replicates {
                rows.push(simulate_one(&mut rng, treatment, model, false).0);
            }
            for metric in 0..METRIC_COUNT {
                let mean = kb_sum_iter(rows.iter().map(|r| r[metric])) / replicates as f64;
                let var = kb_sum_iter(rows.iter().map(|r| (r[metric] - mean).powi(2)))
                    / replicates as f64;
                out.push(mean);
                out.push(var.sqrt());
            }
        }
    }
    out
}

/// Raw activity counters for the six cells; per cell two epochs (early, late),
/// each [at4, no_switch, next_loss, gross, cancel].
pub fn run_activity(replicates: usize, seed: u32) -> Vec<i64> {
    let mut rng = RubyMt19937::new(seed);
    let mut out = vec![0i64; CELLS * 2 * ACTIVITY_FIELDS];
    let mut cell = 0usize;
    for model in 0..2u8 {
        for treatment in 1..=3i32 {
            let base = cell * 2 * ACTIVITY_FIELDS;
            for _ in 0..replicates {
                let stats = simulate_one(&mut rng, treatment, model, true).1;
                for e in 0..2 {
                    for f in 0..ACTIVITY_FIELDS {
                        out[base + e * ACTIVITY_FIELDS + f] += stats[e][f];
                    }
                }
            }
            cell += 1;
        }
    }
    out
}

/// Writes 72 doubles (6 cells x 6 metrics x [mean, sd]).
///
/// # Safety
/// `out` must point to 72 writable doubles.
#[no_mangle]
pub unsafe extern "C" fn rithm_ssm_run_stats(replicates: i64, seed: u32, out: *mut f64) -> i32 {
    if out.is_null() || replicates <= 0 || replicates > 1_000_000_000 {
        return -1;
    }
    let vals = run_stats(replicates as usize, seed);
    unsafe { std::slice::from_raw_parts_mut(out, vals.len()) }.copy_from_slice(&vals);
    0
}

/// Writes 60 i64 counters (6 cells x 2 epochs x 5 fields).
///
/// # Safety
/// `out` must point to 60 writable i64 values.
#[no_mangle]
pub unsafe extern "C" fn rithm_ssm_run_activity(replicates: i64, seed: u32, out: *mut i64) -> i32 {
    if out.is_null() || replicates <= 0 || replicates > 1_000_000_000 {
        return -1;
    }
    let vals = run_activity(replicates as usize, seed);
    unsafe { std::slice::from_raw_parts_mut(out, vals.len()) }.copy_from_slice(&vals);
    0
}
