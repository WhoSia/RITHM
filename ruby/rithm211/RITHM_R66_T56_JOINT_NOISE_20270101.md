# RITHM-2.11 R66-T56 — Joint (rho_hat, t5) Noise: Direct Measurement, Design-Level Pooled Boundary and Coupled-Gap Abstention

2027-01-01 KST. OPEN; synthetic theory, no participant data. Base `main` `56c1775`; prereg
`RITHM_R66_T56_JOINT_NOISE_PREREG_20270101.md` committed as `50be5cd` before the confirmatory
run. Parents T55 §G/§J, T54, T53, T52, T51, T50. Labels: FACT, COMPUTATIONAL, INFERENCE.

## A. Question and frozen frame (FACT)

T55 applied nine rho_hat-noise arms on the T53/T54 frame: K1 passed, K4 failed and after
K1-K5 no arm survived; T55 §G named the joint noise of (rho_hat, t5) or an external
design-level boundary as the next lever. T56 asks: (1) why K4 fails structurally on the
stored T55 numbers; (2) what the joint (rho_hat, t5) noise is, measured directly; (3)
whether a threshold-side design-level fix beats the {E3, E5} frontier: E12_lambda shrinks
the per-row anchor threshold t5 toward the cell-level pooled boundary t_pool (design-level
boundary, lambda in {0.25, 0.5, 0.75, 1.0}); E13_tau abstains to E3 inside the joint gap
band tau * s_gap (SD of t5 - rho_hat on the gate-open interior rows, tau in {0.25, 0.5, 1.0}).

Frozen: the T55 70-cell frame unchanged (seed 20261232; 60 T54 cells + ten n = 10000 probe
cells at M = 10000; worlds H/K, baseline 33/20, rho*_H = 0.3563377855762418). One
confirmatory run: 70 cells, 153 s (T51 kernel for n in {200, 2000, 20000}; pure-Ruby T50
simulator for the n = 10000 probe and rho = 1.0). `R66_T56_RESULTS.json` sha256
db24ad288937bc1770e07ff5569fbae734b200a1c4c01d1af3bbdc6edfe03741.

## B. Why K4 broke: structural recheck (FACT)

Every T55 arm is a monotone nondecreasing function of x = rho_hat within a cell (cell-constant
scaling c x for E10_js_*, additive shifts for E11_*, monotone positive-part EB for
E10_eb_emp), and release_from_law(L5, y) is nonincreasing in y; so each arm is the same
per-row comparison x < T_a(row) with a shifted threshold. The nine arms move one degree of
freedom, release propensity, and the arm regrets at rho = 1/4 and rho = 1/2 are anti-ranked
(H M = 10000, stored T55 JSON, average-rank Spearman):

| n | 1/4 vs 1/2 | 1/4 vs 3/8 |
|---:|---:|---:|
| 2000 | -0.937 | -0.992 |
| 10000 | -0.895 | -0.917 |
| 20000 | -0.852 | -0.958 |

(The prereg text quoted -0.917 / -0.883 / -0.800 from a quick pass; recomputed with
average ranks the values above hold, criterion <= -0.7 in all six.) At n = 2000 the six
arms with regret(1/4) <= E5(1/4) = .00286 have regret(1/2) .00415-.03244, all above E5
.00289; the only arms at or below E5(1/2) are E11_high_1 .00013 and E11_high_2 0, whose
regret(1/4) .00995 / .01980 exceeds the K3 bound .00215. K4 fails structurally inside the
T55 family: no monotone relocation of x passes K3 at 1/4 and the E5 bound at 1/2 at once.

## C. Joint (rho_hat, t5) noise, measured directly (COMPUTATIONAL)

H M = 10000 n = 2000, gate-open rows with finite x and t5 (d_g = 300 in every H cell;
t3 rows are the gate-open interior rows, 140-155):

| rho | sd_x | sd_t5 | corr_xt | gap_sd | var_ratio | corr_tu | corr_xm2 | corr_x3 | corr_t3m2 |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 0 | .0695 | .0577 | +.060 | .0876 | .941 | +.977 | +.069 | -.051 | +.327 |
| 1/8 | .0751 | .0577 | +.077 | .0912 | .926 | +.975 | -.067 | -.031 | +.311 |
| 1/4 | .0776 | .0581 | +.061 | .0941 | .941 | +.975 | -.228 | -.114 | +.310 |
| 3/8 | .0844 | .0583 | +.047 | .1003 | .956 | +.972 | -.354 | -.231 | +.241 |
| 1/2 | .0978 | .0587 | +.046 | .1117 | .959 | +.969 | -.410 | -.228 | +.180 |
| 3/4 | .1357 | .0598 | +.100 | .1427 | .926 | +.958 | -.449 | -.238 | -.036 |
| 9/10 | .1538 | .0618 | +.093 | .1604 | .936 | +.942 | -.502 | -.174 | -.139 |
| 1 | .1664 | .0669 | +.043 | .1766 | .970 | +.841 | -.294 | +.022 | -.490 |

Frontier cells at n = 10000 and n = 20000: sd_t5 .0299-.0312 at n = 10000 and .0226-.0236
at n = 20000; |corr_xt| .033-.089; var_ratio .944-.976 (n = 10000) and 1.014-1.026
(n = 20000); corr_tu .781-.897; corr_xm2 -.313..-.497; corr_x3 -.082..-.284;
corr_t3m2 -.022..+.157. s_gap (y-interior gap SD used by E13) is .083-.096 at n = 2000,
.069-.085 at n = 10000 and .074-.085 at n = 20000. K cells n >= 2000 have no crossing
(t5 nil, t5_rows = 0), so no joint diagnostic row is defined there.

**Reading (INFERENCE, from the table).** The T55 §G sentence ("rho_hat and m2 share the
same sample, so a high m2 lowers rho_hat and raises the threshold at once") does not hold
for the anchor threshold t5: corr(x, t5) is small and positive (.033-.089 at the frontier,
never near -0.3), and gap_var / (sd_x^2 + sd_t5^2) is .93-.98 (n = 2000, 10000) and
1.01-1.03 (n = 20000), i.e. the gap variance is the additive sum of the two variances.
t5 noise is dominated by the reset draw u (corr_tu .78-.98) and halves with n (.058 ->
.030 -> .023). The negative statistic-boundary correlation lives in the interior threshold
t3 instead: corr(x, t3) is negative in all nine frontier combinations (-.082 to -.284) and
tracks m2 (corr(x, m2) -.23..-.50; corr(t3, m2) +.08..+.33 at n = 2000 and 20000, about
zero at n = 10000). That asymmetry is why E3 and E5 differ: the interior threshold t3
moves against rho_hat (E3 has the better 1/4 cell), while the anchor threshold t5 does not.

## D. Pooled boundary, E12 and E13 arms (COMPUTATIONAL)

Pooled boundary calibration t_pool from the cell's gate-open means (mean m1, mean u):
H M = 10000 n = 2000 .3614-.3640; n = 10000 .3571-.3612; n = 20000 .3543-.3575; max
|t_pool - rho*_H| = .00761 over all 24 H M = 10000 cells; H M = 2000 cells status ok in
all 16 n >= 2000 cells; K n >= 2000 status 'no_crossing' (all 10), n = 200 status
'undefined' (all 20). t_pool is close to the oracle boundary E0 uses but is estimated only
from the cell's own rows.

H M = 10000 regret (frontier; wrong-row counts in brackets out of 300; miss / 300 =
9.2e-5 at 1/4, 1.6e-5 at 3/8, 1.26e-4 at 1/2):

| rho | n | E0 | E2 | E3 | E5 | E12_0.25 | E12_0.5 | E12_0.75 | E12_1.0 | E13_0.25 | E13_0.5 | E13_1.0 |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1/4 | 2000 | .00203 | .00774 | .00203 | .00286 | .00276 | .00230 | .00203 | .00203 | .00239 | .00221 | .00203 |
| 1/4 | 10000 | .00359 | .00829 | .00286 | .00332 | .00332 | .00341 | .00350 | .00359 | .00304 | .00304 | .00286 |
| 1/4 | 20000 | .00304 | .00783 | .00258 | .00286 | .00267 | .00276 | .00304 | .00295 | .00286 | .00267 | .00258 |
| 3/8 | 2000 | .00216 | .00218 | .00276 | .00237 | .00237 | .00237 | .00226 | .00224 | .00247 | .00257 | .00273 |
| 3/8 | 10000 | .00200 | .00195 | .00257 | .00203 | .00203 | .00208 | .00206 | .00201 | .00231 | .00245 | .00252 |
| 3/8 | 20000 | .00208 | .00221 | .00265 | .00210 | .00208 | .00205 | .00208 | .00210 | .00237 | .00249 | .00262 |
| 1/2 | 2000 | .00113 | .00691 | .00767 | .00289 | .00226 | .00151 | .00113 | .00138 | .00390 | .00465 | .00704 |
| 1/2 | 10000 | .00163 | .00603 | .00641 | .00239 | .00189 | .00176 | .00176 | .00163 | .00339 | .00440 | .00603 |
| 1/2 | 20000 | .00239 | .00830 | .00880 | .00327 | .00314 | .00289 | .00264 | .00239 | .00453 | .00566 | .00792 |

- E12_1.0 equals the oracle-boundary E0 regret in 19 of 24 H M = 10000 cells (max
  difference .00025, mean .00002): the pooled boundary recovers the oracle rule from the
  cell's own gate-open means. Wrong rows at 1/2 n = 2000: E12_1.0 11 vs E5 23 vs E3 61;
  n = 10000: 13 vs 19 vs 51; n = 20000: 19 vs 26 vs 70. At 3/8: 138/146/170 (n = 2000),
  124/125/158 (n = 10000), 129/129/163 (n = 20000) for E12_1.0/E5/E3.
- At rho = 1/4 E12_1.0 equals E3 and beats E5 at n = 2000 (22 wrong vs 31), but at
  n = 10000 it has 39 wrong vs E3 31 and E5 36, and at n = 20000 32 wrong vs E3 28 and
  E5 31. Even E0 (the exact boundary with the same noisy rho_hat) has 39 and 33 wrong
  there: at 1/4 the interior-law E3 is better than the exact boundary itself by 4-8 rows.
- E12_0.75 hits E0 at 1/2 n = 2000 (.00113) and 1/4 n = 2000 (.00203), and E12_0.25 is
  the closest to E5 at 3/8; no lambda dominates the others in every cell.
- E13 (coupled-gap abstention) is negative as predicted: at n = 2000 it raises regret at
  3/8 (.00247-.00273 vs E5 .00237) and 1/2 (.00390-.00704 vs E5 .00289), and only buys
  the 1/4 cell (E13_1.0 .00203 = E3 < E5 .00286). It reproduces the E5->E3 1-D trade-off.
- M = 2000 H cells (n = 2000 and 20000): E12_1.0 is below E5 in 13 of 16 cells (e.g.
  rho = 1/2 n = 2000 .00880 vs .00937; rho = 3/4 n = 2000 .00261 vs .00296; rho = 1
  n = 2000 .00086 vs .00115), so the pooled boundary does not degrade the small-panel cells.

## E. Pre-registered predictions (verdicts)

- P0 PASS. Spearman values in §B all <= -0.7; the nine T55 arms are monotone nondecreasing
  in x by code inspection.
- P1 PASS. 70 T56 cells; all 1712 inherited T50-T55 field values equal `R66_T55_RESULTS.json`
  (0 mismatches; E0-E6, diag, branch, t53, threshold, rho_stats, arms).
- P2 (a) PASS. |corr_xt| .033-.089 in all 9 frontier combos (< 0.25).
- P2 (b) PASS. sd_t5 .0577-.0587 (n = 2000), .0299-.0312 (n = 10000), .0226-.0236
  (n = 20000), all inside the bands and all below sd_x (.0776-.1056).
- P2 (c) PASS. var_ratio .941-.976 (n = 2000, 10000) and 1.014-1.026 (n = 20000), all in
  [0.85, 1.15].
- P2 (d) PASS. corr_tu .781-.975 (> 0.5); corr_xm2 -.228..-.497 (< -0.10) in all 9.
- P2 (e) PARTIALLY REFUTED. corr_x3 < -0.10 in 8 of 9 (fails at n = 20000 rho = 1/4,
  -0.082); corr_t3m2 > 0 at n = 2000 (+.180..+.310) and n = 20000 (+.081..+.157) but
  -0.007..-0.022 at n = 10000. The t3 anti-correlation direction holds; the t3-m2 sign is
  not uniform in n.
- P3 PASS. All 20 n = 200 cells: gate_open = 0, pool 'undefined', every T56 arm equals E2
  in p_release and regret; all 10 K cells with n >= 2000: every arm p_release = 0, regret = 0.
- P4 PASS. All 24 H M = 10000 cells pool 'ok' with |t_pool - rho*_H| .00024-.00761 <= .02;
  K n >= 2000 'no_crossing' (10/10); n = 200 'undefined' (20/20).
- P5 PASS. Frontier mean over 9 comparisons: E12_1.0 .00226 < E5 .00267 < E3 .00426 (a);
  E12_1.0 <= min(E3, E5) in 7 of 9 comparisons (b) (fails at 1/4 n = 10000 and n = 20000).
- P6 PASS. rho = 1/2: n = 2000 E12_1.0 .00138 < E5 .00289 < E3 .00767; n = 10000 .00163
  < .00239 < .00641; E12_1.0 .00138 <= E12_0.25 .00226 at n = 2000.
- P7 PASS. n = 2000: 3/8 E13 .00247/.00257/.00273 > E5 .00237; 1/2 E13
  .00390/.00465/.00704 > E5 .00289; 1/4 E13_1.0 .00203 < E5 .00286.
- P8 PASS. H M = 10000 rho in {3/4, 9/10, 1} all three n: E12_1.0 regret 0 in 9 of 9
  (<= .001).

## F. Kill criteria K1-K5 and verdict

- K1 (n = 200 defence): all 7 arms pass. K2 (K control): all 7 arms pass.
- K3 (rho = 1/4 price): E12_0.25 fails all three n; E12_0.5 fails 2000 / 10000 / 20000;
  E12_0.75 passes n = 2000 (.00203 <= .00215) but fails n = 10000 (.00350 > .00292) and
  n = 20000 (.00304 > .00262); E12_1.0 fails n = 10000 (.00359 > .00292) and n = 20000
  (.00295 > .00262); E13_1.0 passes K3 but fails K4-half and K5; E13_0.25/0.5 fail K3,
  K4-half and K5.
- K4 (Pareto): all E12 arms pass the 1/2 half (regret <= E5 at all three n) and K5
  (regret(3/8) <= max(E2, E5)), but no arm passes K3 at all three n. **K4 still fails**:
  zero arms survive K1-K5.
- **Verdict: MIXED** (prereg rule: P5(a), P5(b) and P6 hold, but E12_1.0 is killed at K3
  on rho = 1/4 at n = 10000 and n = 20000; E13 is NEGATIVE as predicted). E12_1.0 beats
  E5 and E3 on the frontier mean and in 7 of 9 frontier comparisons; on rho = 1/4 it is
  3-8 wrong rows behind E3 at n = 10000 and 20000 and 1 row behind E5 at n = 20000.

## G. Reading (INFERENCE)

- The joint noise named by T55 is additive and asymmetric: the anchor threshold t5 is an
  independent reset-draw noise (corr with x ~ 0, SD halves with n), while the interior
  threshold t3 is anti-correlated with rho_hat through m2. A marginal transform of x
  (T55) cannot touch either; a threshold-side design-level boundary removes t5 noise
  almost entirely (E12_1.0 equals E0 in 19 of 24 cells).
- The residual obstruction is not threshold noise but the rho = 1/4 cell, where the
  statistic-and-threshold correlation of the interior law t3 lets E3 beat even the exact
  boundary E0 by 4-8 wrong rows at n = 10000/20000. That is a law-side effect, not a scale
  effect of rho_hat or t5.
- Scope: E12 pools moments over the cell's rows and presumes exchangeable replicates of
  one law (a design-level boundary in the synthetic cell design). It is not a per-row
  rule and does not transfer to a panel whose rows have different laws. Synthetic only:
  no empirical, causal or welfare claim.

## H. Part B — Python -> Ruby 1:1 port (ashraf_moments feasibility check)

- Target: `ruby/rithm211/post_audit/ashraf_moments/verify_feasibility.py` (15 lines, stdlib
  only; reads registered `moment_results.json`, 50-step integer bitset DP, prints one line)
  -> `verify_feasibility.rb` (37 lines, same DP, same truncation mask and check).
- Byte parity: Ruby stdout == Python stdout == "Feasible integer moment pairs: 20/20\n"
  (sha256 0e7516370a1448e54788b4463bf609c2e59cab957d43383b3df93d048d3c83a1; `cmp` equal).
  `test_verify_feasibility.rb`: 3 runs, 6 assertions, 0 failures (asserts the Python
  stdout sha256, the 20 registered targets and an infeasible-target raise).
- Timing (same machine, same 50-step DP): Ruby 83.1 ms vs Python 32.4 ms per in-process
  call (N = 100 Ruby bench, N = 20 x 5 Python timeit) — Ruby is 2.57x slower on this
  big-integer bitset DP; subprocess min 112 ms (Ruby) vs 50 ms (Python). Absolute cost is
  under 0.12 s, so no acceleration is warranted; the Python file is untouched (Python +0 B).

## I. Verification

- `ruby ruby/rithm211/test_r66_t56_joint_noise.rb`: 7 runs, 2404 assertions, 0 failures.
- `ruby ruby/bin/rithm verify`: 15/15 suites PASS (T42, T43, T44, T46/T49 exact, T48,
  T50-T56, SSM x3).
- `ruby ruby/rithm211/post_audit/ashraf_moments/test_verify_feasibility.rb`: 3 runs,
  6 assertions, 0 failures; standalone script output byte-identical to the Python script.
- Python regression (T45 3, T46 4, T47 7, T48 9, T49 6): 29 tests OK; no `.py` file changed
  (Python +0 B). Rust crate untouched (0 lines; the T51 kernel binary built from the same
  source serves n in {200, 2000, 20000}).
- No workflow file touched.

## J. Reproduction

```
ruby ruby/rithm211/r66_t56_study.rb                  # 70 cells, ~153 s
ruby ruby/rithm211/test_r66_t56_joint_noise.rb       # 7 tests, 2404 assertions
ruby ruby/bin/rithm verify                           # 15/15 suites
ruby ruby/rithm211/post_audit/ashraf_moments/verify_feasibility.rb
ruby ruby/rithm211/post_audit/ashraf_moments/bench_verify_feasibility.rb
python3 ruby/rithm211/post_audit/ashraf_moments/verify_feasibility.py   # byte-identical
```

R66_T56_RESULTS.json sha256 db24ad288937bc1770e07ff5569fbae734b200a1c4c01d1af3bbdc6edfe03741.

## K. Next steps

1. rho = 1/4: measure why the interior-law threshold t3 beats the exact boundary E0 by
   4-8 rows at n = 10000/20000; candidate: shrink the interior threshold t3 toward the
   pooled boundary (E12 shrank t5 only), or a combined pooled-moment estimator using
   (m1, m2, u).
2. E12 presumes exchangeable replicate rows; a single-sample version that pools over
   agents/groups inside one row is open and needs its own preregistration.
3. Keep the two negative results together: T55 rho_hat scale transforms and T56 E13
   coupled-gap abstention both reproduce the E3-E5 1-D trade-off; E12 is the first arm
   that lowers the frontier mean, and it does it on the threshold side, not on rho_hat.
