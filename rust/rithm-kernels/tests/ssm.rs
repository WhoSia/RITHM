//! Ruby parity tests for the SSM generative kernel (replicates=30, seed=20261104).
//! Reference values were produced by the original pure-Ruby implementation
//! (`Rithm210GenerativeSSM.run` / `Rithm210GenerativeSSMActivity.run`).

use rithm_kernels::ssm::{rithm_ssm_run_activity, rithm_ssm_run_stats, run_activity, run_stats};

const STATS: [f64; 72] = [
    4.683333333333334, 0.2852873794770615, 4.27, 0.13759844960366857,
    3.94, 0.3746998799039039, 4.133333333333334, 0.34480268109295337,
    4.383333333333334, 0.11960583412006098, 4.11, 0.25146238950056393,
    4.6866666666666665, 0.37079494183293393, 4.319999999999999, 0.18601075237738277,
    4.073333333333333, 0.2780087928265739, 4.180000000000001, 0.24413111231467405,
    4.4075, 0.18629054368557368, 4.145, 0.12786711852544422,
    4.8516666666666675, 0.5813036116255333, 4.48, 0.34462540049547513,
    4.003333333333333, 0.1079608982713443, 4.086666666666667, 0.24184476196289403,
    4.600416666666666, 0.3922223451762476, 4.0775, 0.07808915844511757,
    4.6850000000000005, 0.39478897316583367, 4.408333333333333, 0.12455476261022258,
    3.896666666666667, 0.3391001163209604, 4.15, 0.4801041553663121,
    4.463333333333334, 0.14042099399860256, 4.116666666666666, 0.3334999583541537,
    4.683333333333334, 0.31446603773522014, 4.383333333333334, 0.2285218200133681,
    3.94, 0.24979991993593592, 4.066666666666666, 0.27608372321131547,
    4.480833333333334, 0.1669185596497752, 4.033333333333333, 0.14452988925785867,
    4.785, 0.5546996184122238, 4.475, 0.35089172119045503,
    4.01, 0.15351438586225935, 4.13, 0.2647640458974746,
    4.547916666666667, 0.35426101684429734, 4.065833333333333, 0.08955522814938771,
];

const ACTIVITY: [i64; 60] = [
    106, 33, 294, 120, 15, 162, 68, 267, 123, 20,
    117, 34, 312, 132, 20, 153, 63, 252, 142, 27,
    128, 81, 147, 107, 16, 149, 84, 249, 173, 18,
    113, 33, 345, 147, 20, 135, 34, 354, 150, 22,
    104, 23, 321, 123, 19, 130, 34, 228, 170, 32,
    132, 84, 267, 109, 11, 154, 84, 324, 160, 18,
];

#[test]
fn stats_match_ruby_reference_exactly() {
    let got = run_stats(30, 20261104);
    assert_eq!(got.len(), STATS.len());
    for (i, (g, e)) in got.iter().zip(STATS.iter()).enumerate() {
        assert_eq!(g.to_bits(), e.to_bits(), "stats index {i}: {g} vs {e}");
    }
}

#[test]
fn activity_matches_ruby_reference_exactly() {
    let got = run_activity(30, 20261104);
    assert_eq!(got.as_slice(), &ACTIVITY[..]);
}

#[test]
fn ffi_exports_fill_buffers_and_reject_invalid_arguments() {
    let mut stats = [0.0f64; 72];
    let rc = unsafe { rithm_ssm_run_stats(30, 20261104, stats.as_mut_ptr()) };
    assert_eq!(rc, 0);
    assert_eq!(stats.as_slice(), run_stats(30, 20261104).as_slice());

    let mut activity = [0i64; 60];
    let rc = unsafe { rithm_ssm_run_activity(30, 20261104, activity.as_mut_ptr()) };
    assert_eq!(rc, 0);
    assert_eq!(activity.as_slice(), &ACTIVITY[..]);

    let rc = unsafe { rithm_ssm_run_stats(0, 20261104, stats.as_mut_ptr()) };
    assert_eq!(rc, -1);
    let rc = unsafe { rithm_ssm_run_activity(30, 20261104, std::ptr::null_mut()) };
    assert_eq!(rc, -1);
}
