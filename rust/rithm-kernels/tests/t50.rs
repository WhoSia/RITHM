//! Ruby parity tests for the R66-T50 simulator kernel.
//!
//! Reference rows were produced by the pure-Ruby fallback
//! (`R66T50Sim.simulate_cell`) for world K, groups = 5, periods = 8,
//! rho = 0.5, reps = 2, reset_n = 20, seed = 20261232.

use rithm_kernels::t50::{rithm_t50_cell, simulate_cell};

const REF: [[u64; 4]; 2] = [
    [0x3fd9b8836191df28, 0x3fbf7d8383696124, 0xbfe87f1cfb2c399c, 0x4012ffffffffffff],
    [0x3fe0333333333333, 0x3fd40fedcba98765, 0xbfca3e76c8b4395f, 0x400a000000000000],
];

#[test]
fn matches_ruby_reference_bit_for_bit() {
    let rows = simulate_cell(20261232, 5, 8, 0.5, 3.0 / 7.0, [0.2, 0.55], 2, 20);
    assert_eq!(rows.len(), 2);
    for (r, (row, want)) in rows.iter().zip(REF.iter()).enumerate() {
        for (j, (got, w)) in row.iter().zip(want.iter()).enumerate() {
            assert_eq!(got.to_bits(), *w, "row {r} col {j}: {got}");
        }
    }
}

#[test]
fn ffi_export_fills_buffer_and_rejects_invalid_arguments() {
    let mut out = [0.0f64; 8];
    let rc = unsafe {
        rithm_t50_cell(20261232, 5, 8, 0.2, 0.55, 3.0 / 7.0, 0.5, 2, 20, out.as_mut_ptr())
    };
    assert_eq!(rc, 0);
    for (i, want) in REF.iter().flatten().enumerate() {
        assert_eq!(out[i].to_bits(), *want);
    }
    let bad = |groups: i64, rho: f64, out: *mut f64| unsafe {
        rithm_t50_cell(20261232, groups, 8, 0.2, 0.55, 3.0 / 7.0, rho, 2, 20, out)
    };
    assert_eq!(bad(0, 0.5, out.as_mut_ptr()), -1);
    assert_eq!(bad(5, 1.0, out.as_mut_ptr()), -1);
    assert_eq!(bad(5, 0.5, std::ptr::null_mut()), -1);
}
