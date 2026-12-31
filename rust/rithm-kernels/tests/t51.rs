//! Ruby parity tests for the R66-T51 reset-budget sweep kernel.
//!
//! Reference rows were produced by the pure-Ruby fallback
//! (`R66T50Sim.simulate_cell`) for world K, groups = 5, periods = 8,
//! rho = 0.5, reps = 2, seed = 20261232 at reset budgets n = 200 and n = 20000.

use rithm_kernels::t51::{rithm_t51_cell, simulate_cell};

const REF_200: [[u64; 4]; 2] = [
    [0x3fd9b8836191df28, 0x3fbf7d8383696124, 0xbfe87f1cfb2c399c, 0x400b000000000000],
    [0x3fd6666666666666, 0x3faeb851eb851eb7, 0x7ff8000000000000, 0x4007ffffffffffff],
];

const REF_20000: [[u64; 4]; 2] = [
    [0x3fd9b8836191df28, 0x3fbf7d8383696124, 0xbfe87f1cfb2c399c, 0x4009aa7ef9db22d1],
    [0x3fde36c5a7e36c5a, 0x3fc3f2ccde37dc58, 0x7ff8000000000000, 0x4009645a1cac0831],
];

fn bits(rows: &[[f64; 4]]) -> Vec<[u64; 4]> {
    rows.iter()
        .map(|r| [r[0].to_bits(), r[1].to_bits(), r[2].to_bits(), r[3].to_bits()])
        .collect()
}

#[test]
fn matches_ruby_reference_bit_for_bit_at_both_budgets() {
    let args = (20261232, 5, 8, 0.5, 3.0 / 7.0, [0.2, 0.55], 2);
    let rows = simulate_cell(args.0, args.1, args.2, args.3, args.4, args.5, args.6, 200).unwrap();
    assert_eq!(bits(&rows), REF_200);
    let rows = simulate_cell(args.0, args.1, args.2, args.3, args.4, args.5, args.6, 20000).unwrap();
    assert_eq!(bits(&rows), REF_20000);
    assert!(simulate_cell(args.0, args.1, args.2, args.3, args.4, args.5, args.6, 2000).is_some());
    assert!(simulate_cell(args.0, args.1, args.2, args.3, args.4, args.5, args.6, 100).is_none());
}

#[test]
fn ffi_export_fills_buffer_and_rejects_invalid_budget_or_pointers() {
    let mut out = [0.0f64; 8];
    let rc = unsafe {
        rithm_t51_cell(20261232, 5, 8, 0.2, 0.55, 3.0 / 7.0, 0.5, 2, 200, out.as_mut_ptr())
    };
    assert_eq!(rc, 0);
    for (i, want) in REF_200.iter().flatten().enumerate() {
        assert_eq!(out[i].to_bits(), *want);
    }
    let call = |n: i64, out: *mut f64| unsafe {
        rithm_t51_cell(20261232, 5, 8, 0.2, 0.55, 3.0 / 7.0, 0.5, 2, n, out)
    };
    assert_eq!(call(100, out.as_mut_ptr()), -1);
    assert_eq!(call(2000, std::ptr::null_mut()), -2);
}
