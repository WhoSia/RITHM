# RITHM-2.11 R66-T51 — Reset-Budget Sweep for the Combined Fiber Estimator: Baseline-Moment vs Reset-Budget Noise and the E2 Boundary-Consistent Projection

2026-12-31 KST. OPEN; synthetic theory, no participant data. Base `main` `54fd815`; prereg `RITHM_R66_T51_RESET_BUDGET_PREREG_20261231.md` committed as `f321e9c` before the confirmatory run. Parent T50 §E.3/scope; T49; T48/T47/T46/T45/T43 fiber. Labels: FACT, COMPUTATIONAL, INFERENCE.

## A. Question and frozen objects (FACT)
T50 fixed n = 2000 and left n in {200, 20000} untested. T51 sweeps n in {200, 2000, 20000} over
T50's 12 (world, M, rho) cells with the T50 estimators E0/E1/E2/O1/O2/O3 unchanged. Reset-budget
variance Var(u_hat) = c_w / n with c_H = 18, c_K = 2925/242: SD(u_hat) = 0.3000 / 0.09487 / 0.0300
(H) and 0.2458 / 0.07774 / 0.02458 (K) at n = 200 / 2000 / 20000. At the exact moments (2/5, 19/100)
the release region in u is [3.4467602701, infinity) at rho = 0, E1 [3.7190599625, 5.2220680487] and
E2 [3.7190599625, infinity) at rho = 1/4, and empty at rho = 1/2, 9/10 and K rho = 1/2. Gap and
n* = c_w / gap^2: H rho = 0 gap .55324, n* = 58.8; H rho = 1/4 gap .28094, n* = 228.1; K rho = 0
gap .26494, n* = 172.2 (SD/gap = .54/.17/.054, 1.07/.34/.11, .93/.29/.093 at n = 200/2000/20000).

## B. Confirmatory simulation (COMPUTATIONAL)
Seed 20261232, fresh native Ruby MT19937 stream per cell, T = 40 (+2 burn-in), 600 replicates (M = 2000) and 300 (M = 10000). P(release) / regret per deployment group-period, M = 10000:

| world | rho | n | E0 | E1 | E2 | O1 | O2 |
|---|---:|---:|---|---|---|---|---|
| H | 0 | 200 | 1.000/0.00000 | 0.900/0.00917 | 0.920/0.00733 | 0.970/0.00275 | 0.917/0.00764 |
| H | 0 | 2000 | 1.000/0.00000 | 0.923/0.00703 | 0.967/0.00306 | 1.000/0.00000 | 0.927/0.00672 |
| H | 0 | 20000 | 1.000/0.00000 | 0.943/0.00519 | 0.963/0.00336 | 1.000/0.00000 | 0.943/0.00519 |
| H | 1/4 | 200 | 0.890/0.00304 | 0.593/0.01124 | 0.637/0.01004 | 0.723/0.00764 | 0.697/0.00838 |
| H | 1/4 | 2000 | 0.927/0.00203 | 0.683/0.00875 | 0.720/0.00774 | 0.877/0.00341 | 0.697/0.00838 |
| H | 1/4 | 20000 | 0.890/0.00304 | 0.693/0.00847 | 0.717/0.00783 | 0.887/0.00313 | 0.690/0.00857 |
| H | 1/2 | 200 | 0.037/0.00138 | 0.130/0.00490 | 0.137/0.00515 | 0.017/0.00063 | 0.137/0.00515 |
| H | 1/2 | 2000 | 0.030/0.00113 | 0.180/0.00679 | 0.183/0.00691 | 0.023/0.00088 | 0.177/0.00666 |
| H | 1/2 | 20000 | 0.063/0.00239 | 0.220/0.00830 | 0.220/0.00830 | 0.053/0.00201 | 0.223/0.00842 |
| H | 9/10 | 200 | 0.000/0.00000 | 0.000/0.00000 | 0.000/0.00000 | 0.000/0.00000 | 0.000/0.00000 |
| H | 9/10 | 2000 | 0.000/0.00000 | 0.000/0.00000 | 0.000/0.00000 | 0.000/0.00000 | 0.000/0.00000 |
| H | 9/10 | 20000 | 0.000/0.00000 | 0.000/0.00000 | 0.000/0.00000 | 0.000/0.00000 | 0.000/0.00000 |
| K | 0 | 200 | 1.000/0.05888 | 0.117/0.00687 | 0.117/0.00687 | 0.120/0.00707 | 0.000/0.00000 |
| K | 0 | 2000 | 1.000/0.05888 | 0.000/0.00000 | 0.000/0.00000 | 0.000/0.00000 | 0.000/0.00000 |
| K | 0 | 20000 | 1.000/0.05888 | 0.000/0.00000 | 0.000/0.00000 | 0.000/0.00000 | 0.000/0.00000 |
| K | 1/2 | 200 | 0.060/0.00652 | 0.003/0.00036 | 0.003/0.00036 | 0.003/0.00036 | 0.000/0.00000 |
| K | 1/2 | 2000 | 0.053/0.00580 | 0.000/0.00000 | 0.000/0.00000 | 0.000/0.00000 | 0.000/0.00000 |
| K | 1/2 | 20000 | 0.027/0.00290 | 0.000/0.00000 | 0.000/0.00000 | 0.000/0.00000 | 0.000/0.00000 |

M = 2000, regret only, n = 200 / 2000 / 20000 (P(release), projected, diagnostics in `R66_T51_RESULTS.json`):

| world | rho | E0 | E1 | E2 | O1 | O2 |
|---|---:|---|---|---|---|---|
| H | 0 | .00199/.00168/.00168 | .03147/.02398/.02658 | .02765/.02093/.02368 | .00657/.00183/.00168 | .02658/.02383/.02643 |
| H | 1/4 | .00755/.00728/.00838 | .01437/.01239/.01253 | .01382/.01183/.01207 | .01110/.00824/.00857 | .01289/.01243/.01257 |
| H | 1/2 | .00830/.00880/.00786 | .00993/.01282/.01131 | .01006/.01289/.01144 | .00547/.00773/.00754 | .01213/.01320/.01131 |
| H | 9/10 | .00073/.00097/.00097 | .00799/.01089/.01113 | .00799/.01089/.01113 | .00073/.00073/.00097 | .00799/.01113/.01041 |
| K | 0 | .05712/.05721/.05702 | .00550/0/0 | .00550/0/0 | .00726/0/0 | 0/0/0 |
| K | 1/2 | .02680/.02481/.02517 | .00127/0/0 | .00127/0/0 | .00054/0/0 | 0/0/0 |

## C. Pre-registered predictions (verdicts)
- P1 PASS. All 12 n = 2000 cells equal `R66_T50_RESULTS.json` exactly (rho_sd_sqrtM, projected,
  O3 disagreements, E0/E1/E2/O1/O2 p_release and regret).
- P2 PASS. H M = 10000 E1 regret .00917/.01124/.00490 (n=200), .00703/.00875/.00679 (2000),
  .00519/.00847/.00830 (20000), all >= .004; mean E1 regret .00732 at n = 20000 vs .00844 at
  n = 200 (ratio .868 >= .75); E1 - E0 .00352-.00917 >= .002 in all nine cells.
- P3 PASS. K M = 10000 rho = 0 E1 P(release) .117 / .000 / .000, diff .117 >= .04; K M = 2000
  rho = 0 .093 / .000; K M = 10000 rho = 1/2 max .003 <= .03.
- P4 PASS. K M = 10000 rho = 0 n = 200: O1 regret .00707 >= .6 x E1 .00687 (1.03); O1 0 at
  n = 20000; O2 P(release) 0 and regret 0 at every n.
- P5 PASS. H M = 10000: O2 >= O1 at rho 0, 1/4 for every n (n = 200 .00764/.00838 vs .00275/.00764;
  n = 20000 .00519/.00857 vs 0/.00313); O2/E1 .99-1.00 >= .7 at n = 20000; O1(20000) <= .5 x
  O1(200): 0 vs .00275, .00313 vs .00764.
- P6 PASS. E2 <= E1 + .002 in all 36 cells (worst +.00025, H rho = 1/2 n = 200); H rho = 0
  E2 - E1 = -.00183 / -.00397 / -.00183 at n = 200 / 2000 / 20000; mean over H rho 0, 1/4, 1/2:
  E2 - E1 = -.00093 / -.00162 / -.00082; K rho = 0 |P_E2 - P_E1| = 0 at every n.
- P7 PASS. n = 20000 K (both M, rho 0, 1/2): E1 and E2 P(release) 0 everywhere.

## D. Reading (INFERENCE)
- Crossover map. Baseline boundary-threshold SD sigma_B = SD of u_B(m1_hat, m2_hat) is 0.21-0.26
  at M = 10000 and 0.47-0.57 at M = 2000; empirical n_cross = c_w / sigma_B^2 = 237-395
  (M = 10000: H 268-395, K 200-264) and 48-78 (M = 2000). At M = 10000 the reset SD at n = 200
  (.25-.30) is comparable to sigma_B and the crossing sits between 200 and 2000 (analytic gap
  crossover n* 59-228); at n >= 2000 baseline-moment noise dominates. At M = 2000 baseline noise
  dominates at every swept n.
- K false release is pure reset-budget noise: at K M = 10000 rho = 0 n = 200, O1 matches E1 (.120
  vs .117) while O2 is 0; u_hat crosses the interior release threshold 3.4468 (gap .265, SD .246
  = .93 gap). By n = 2000 it is gone for free and stays gone at n = 20000.
- The H-side floor is baseline-moment noise at every n: at n = 20000 O1 is 0 (rho 0) and .0031
  (rho 1/4) while O2 is .0052-.0086 and E1 cannot go below .0052; n = 200 -> 20000 cuts E1 mean 13%.
- E2 stays weakly dominant at every n and its gain does not vanish at large n: conditioning on the
  projection leaves u - u_B baseline-noise driven (.2-.3), so the clipped-law q2 distortion persists
  at n = 20000 (H rho = 0 .00519 -> .00336). E2 equals E1 at K (no projection; K projection
  fraction .033 at n = 200 comes from fallback paths, u > u_B only .007).

## E. Scope and non-claims
Synthetic; worlds H and K only; dose-1 resets; n in {200, 2000, 20000}; native Ruby MT19937 stream (a fresh replicate, not T49 numpy PCG64); one confirmatory run; O1/O2/O3 oracle diagnostics; diagnostics exploratory; no empirical data, no causal or collective-welfare claim; 2.11 OPEN.

## F. Reproduction
```
ruby ruby/rithm211/r66_t51_study.rb                     # Rust kernel, 17 s
RITHM_KERNELS=0 ruby ruby/rithm211/r66_t51_study.rb    # pure-Ruby fallback, ~176 s
ruby ruby/rithm211/test_r66_t51_sweep.rb               # 6 tests, 295 assertions
ruby ruby/bin/rithm verify                             # 9/9 suites including T51
cargo test --release --offline --target x86_64-unknown-linux-musl
cargo clippy --offline --all-targets --target x86_64-unknown-linux-musl -- -D warnings
```
R66_T51_RESULTS.json sha256 2e20c110577f174129532d1ff8320d95339bc287be4100d928e84c7ed4aa7a71 (kernel and
pure-Ruby runs identical for all 36 cells); `bench_r66_t51_kernel.rb` 1121.85 ms -> 49.37 ms on
`t51_cell_n20000_reps100` (22.72x, bit-exact parity, 3 repeats); Rust 17 tests passed, clippy clean.
