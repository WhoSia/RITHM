//! RITHM-2.11 R66-T51 reset-budget sweep kernel.
//!
//! The T51 study sweeps the dose-1 reset budget `n` over the T50 simulator with
//! only `reset_n` changed, so this export reuses `crate::t50::simulate_cell`
//! (same Ruby MT19937 stream, draw order and summation order) and restricts
//! the budget to the frozen T51 set {200, 2000, 20000}.

use crate::t50;

pub const RESET_BUDGETS: [usize; 3] = [200, 2000, 20_000];

/// Same rows as `t50::simulate_cell`; `None` when `reset_n` is not a T51 budget.
#[allow(clippy::too_many_arguments)]
pub fn simulate_cell(seed: u32, groups: usize, periods: usize, rho: f64, w1: f64,
                     qs: [f64; 2], reps: usize, reset_n: usize) -> Option<Vec<[f64; 4]>> {
    if !RESET_BUDGETS.contains(&reset_n) {
        return None;
    }
    Some(t50::simulate_cell(seed, groups, periods, rho, w1, qs, reps, reset_n))
}

/// Writes `4 * reps` doubles: per replicate `[m1_hat, m2_hat, rho_hat, u_hat]`.
/// Returns 0 on success, -1 for invalid arguments or a reset budget outside
/// RESET_BUDGETS, and -2 for a null output pointer.
/// # Safety
/// `out` must point to `4 * reps` writable doubles.
#[no_mangle]
pub unsafe extern "C" fn rithm_t51_cell(seed: u32, groups: i64, periods: i64, q1: f64, q2: f64,
        w1: f64, rho: f64, reps: i64, reset_n: i64, out: *mut f64) -> i32 {
    if out.is_null() {
        return -2;
    }
    let valid = (1..=1_000_000).contains(&groups) && (2..=10_000).contains(&periods)
        && (1..=1_000_000).contains(&reps) && q1 > 0.0 && q1 <= 1.0 && q2 >= q1 && q2 <= 1.0
        && w1 > 0.0 && w1 < 1.0 && (0.0..1.0).contains(&rho)
        && reset_n > 0 && RESET_BUDGETS.contains(&(reset_n as usize));
    if !valid {
        return -1;
    }
    let Some(rows) = simulate_cell(seed, groups as usize, periods as usize, rho, w1, [q1, q2],
                                   reps as usize, reset_n as usize) else {
        return -1;
    };
    let mut flat = Vec::with_capacity(rows.len() * 4);
    for row in &rows {
        flat.extend_from_slice(row);
    }
    unsafe { std::slice::from_raw_parts_mut(out, flat.len()) }.copy_from_slice(&flat);
    0
}
