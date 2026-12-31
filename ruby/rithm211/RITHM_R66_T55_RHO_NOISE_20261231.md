# RITHM-2.11 R66-T55 — rho_hat Noise: Positive-Part James-Stein / Empirical-Bayes Shrinkage toward rho0 = 0 and Multiplier-Bootstrap Bounds

2026-12-31 KST. OPEN; synthetic theory, no participant data. Base `main` `24e4964`; prereg
`RITHM_R66_T55_RHO_NOISE_PREREG_20261231.md` committed as `15fa650` before the confirmatory
run. Parent T54 §E/§H, T53, T52, T51, T50. Labels: FACT, COMPUTATIONAL, INFERENCE.

## A. Question and frozen objects (FACT)

T54's reading left one lever on synthetic data: rho_hat noise (s_rho .069-.166 at M = 10000)
and per-row threshold noise (SD .06 at n = 2000), against the oracle E0 .00203/.00113 at
rho = 1/4, 1/2. DeepSeek 11R proposed two distribution-free corrections - (1) positive-part
James-Stein / empirical-Bayes shrinkage toward rho0 = 0 with a distribution-free variance
upper bound, (2) a multiplier-bootstrap lower bound with a finite-sample Hoeffding/Bentkus
fallback - plus five kill criteria. T55 checks the premises against the code, implements nine
E10/E11 arms on the T53/T54 decision frame and applies K1-K5.

Frozen: worlds H/K, (m1, m2) = (2/5, 19/100), u = 4 / 35/11, baseline 33/20, rho*_H =
0.3563377855762418, E0..E6, seed 20261232, T = 40 + 2 burn-in, M in {2000, 10000} with
600 / 300 replicates, scan H rho in {0, 1/8, 1/4, 3/8, 1/2, 3/4, 9/10, 1}, K rho in {0, 1/2}.
The 60 T54 cells are inherited; the T55 probe adds n = 10000 at M = 10000 for the same ten
(world, rho) cells (pure-Ruby simulator: the T51 kernel guard allows {200, 2000, 20000}
only). 70 cells in total. The brief wrote n in {200, 2000, 10000}: the frozen T51 budgets
stay {200, 2000, 20000} and n = 10000 is the added probe.

## B. Premise check on DeepSeek 11R (FACT / COMPUTATIONAL)

- The 1.36-14.34x ratio (T54 band.normal_ratio, 1.362-14.340 over the n >= 2000 cells) is the
  empirical SD of s_hat over s_hat/sqrt(2(n-1)): a law-inversion quantity built from
  (m1, m2, u), not a variance of rho_hat. rho_hat's own empirical SD is T54 band.s_rho
  .0678-.1703 at M = 10000 (.0661-.1664 in T55 rho_stats.sd at n >= 2000).
- rho_hat is not projected or truncated: it is (1 - s)^2 l_hat / v_hat; the clamp [0, 0.999]
  lives only inside release_from_law. T55 rho_stats at H M = 10000 n = 2000: min rho_hat
  -0.266 at rho = 0, max 1.325 / 1.639 / 1.757 at rho = 3/4 / 9/10 / 1; at n = 200 cells the
  ratio estimator reaches min -3.998 and max 155.5 (v_hat near zero, gate closed there).
- The distribution is right-skewed but not a power-law tail: skewness -0.20 at rho = 0 then
  +0.19 to +1.21 across the 7 positive cells; excess kurtosis +0.33 to +2.87; the ratio bias
  mean - rho is positive in 6 of 8 cells (up to +0.0127 at rho = 1).
- The 24 T54 arms are decision rules on the same 300 rows, not 24 independent coordinates, so
  James-Stein d = 24 cannot be imported. T55 takes the d = 300/600 finite replicate
  estimates of one cell as the JS vector (E10_js_*) and adds the single-coordinate
  positive-part EB (E10_eb_emp).
- The release boundary is rho*_H = 0.3563, not rho0 = 0: exact release_right is True only for
  rho in {0, 1/8, 1/4} of the scan, so shrinkage toward 0 is a bias toward release, not a
  neutral prior.
- A per-row multiplier bootstrap of rho_hat is not computable from the stored rows (the gate
  series behind l_hat, v_hat are not in the row record); the T55 bootstrap is over the d
  replicate estimates of a cell. Hoeffding/Bentkus bound sample means of bounded draws;
  only the Hoeffding radius z_H = R sqrt(ln(2/delta)/(2d)), delta = 0.05, is used.

## C. Variance inputs and shrinkage factors (COMPUTATIONAL)

H M = 10000 n = 2000. v_emp = s_rho^2; v_boot = 95% quantile of B = 1000 multiplier-bootstrap
weighted variances (Exp(1) multipliers, Random.new(20261255)); v_range = (R/2)^2 (Popoviciu);
c_* = max(0, 1 - 298 v / S2); s_used = sqrt(v_boot) (stable in all 70 cells, fallback 0);
z_H = Hoeffding radius. Bootstrap stability: all 70 cells stable, fallback count 0.

| rho | d | mean | sd | min | max | skew | v_emp | v_boot | v_boot/v_emp | c_emp | c_boot | c_df | s_used | z_H |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 0 | 300 | -0.0008 | .0695 | -0.266 | .228 | -0.20 | .00482 | .00557 | 1.154 | .003 | .000 | .000 | .0746 | .0388 |
| 1/8 | 300 | +0.1253 | .0751 | -0.077 | .380 | +0.19 | .00564 | .00647 | 1.146 | .737 | .699 | .000 | .0804 | .0358 |
| 1/4 | 300 | +0.2497 | .0776 | +.019 | .557 | +0.40 | .00602 | .00694 | 1.153 | .912 | .899 | .000 | .0833 | .0422 |
| 3/8 | 300 | +0.3759 | .0844 | +.110 | .660 | +0.40 | .00712 | .00810 | 1.139 | .952 | .946 | .493 | .0900 | .0431 |
| 1/2 | 300 | +0.5057 | .0978 | +.168 | .856 | +0.52 | .00956 | .01105 | 1.156 | .964 | .959 | .557 | .1051 | .0539 |
| 3/4 | 300 | +0.7585 | .1357 | +.368 | 1.325 | +0.93 | .01840 | .02186 | 1.188 | .969 | .963 | .617 | .1479 | .0750 |
| 9/10 | 300 | +0.9074 | .1538 | +.525 | 1.639 | +1.21 | .02367 | .02906 | 1.228 | .972 | .966 | .636 | .1705 | .0873 |
| 1 | 300 | +1.0127 | .1664 | +.668 | 1.757 | +0.86 | .02768 | .03263 | 1.179 | .974 | .969 | .720 | .1806 | .0854 |

The three variance inputs differ by an order of magnitude: v_boot is 1.14-1.23x v_emp
(similar shrinkage, c_boot .899-.969), while the distribution-free Popoviciu bound v_range is
9.3-13.1x v_emp and collapses c_df to 0 at rho <= 1/4 and .49-.72 above. One confirmatory-seed
cell (H M = 10000 rho = 1/4 n = 2000) was printed by a module smoke test after the prereg
commit `15fa650` and before the confirmatory run; nothing in the prereg or the code changed
after it.

## D. Confirmatory simulation (COMPUTATIONAL)

H M = 10000 n = 2000 regret (E5 = T53 E5; arms as in the prereg):

| rho | E0 | E2 | E3 | E5 | E10_js_emp | E10_js_boot | E10_js_df | E10_eb_emp | E11_low_1 | E11_low_2 | E11_high_1 | E11_high_2 | E11_hb |
|---:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| 0 | 0 | .00306 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | .00031 | .00061 | 0 |
| 1/8 | .00040 | .00837 | .00060 | .00060 | .00020 | .00020 | 0 | .00060 | .00020 | 0 | .00279 | .01216 | .00040 |
| 1/4 | .00203 | .00774 | .00203 | .00286 | .00203 | .00175 | 0 | .00221 | .00074 | .00018 | .00995 | .01980 | .00175 |
| 3/8 | .00216 | .00218 | .00276 | .00237 | .00263 | .00268 | .00481 | .00263 | .00383 | .00460 | .00073 | .00003 | .00307 |
| 1/2 | .00113 | .00691 | .00767 | .00289 | .00415 | .00440 | .03244 | .00490 | .01509 | .02816 | .00013 | 0 | .00754 |
| 3/4 | 0 | .00035 | .00035 | 0 | 0 | 0 | .01288 | 0 | .00139 | .02263 | 0 | 0 | 0 |
| 9/10 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | .00726 | 0 | 0 | 0 |
| 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | .00173 | 0 | 0 | 0 |

H M = 10000 n = 10000 (T55 probe):

| rho | E0 | E2 | E3 | E5 | E10_js_emp | E10_js_boot | E10_js_df | E10_eb_emp | E11_low_1 | E11_low_2 | E11_high_1 | E11_high_2 | E11_hb |
|---:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| 0 | 0 | .00489 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | .00031 | 0 |
| 1/8 | .00060 | .00718 | .00040 | .00040 | 0 | 0 | 0 | .00020 | 0 | 0 | .00219 | .00997 | .00020 |
| 1/4 | .00359 | .00829 | .00286 | .00332 | .00203 | .00175 | 0 | .00258 | .00074 | .00028 | .01151 | .02330 | .00193 |
| 3/8 | .00200 | .00195 | .00257 | .00203 | .00260 | .00266 | .00487 | .00273 | .00380 | .00465 | .00028 | .00002 | .00304 |
| 1/2 | .00163 | .00603 | .00641 | .00239 | .00352 | .00365 | .02615 | .00415 | .01458 | .02841 | 0 | 0 | .00541 |
| 3/4 | 0 | .00070 | .00070 | 0 | 0 | 0 | .00035 | 0 | .00035 | .01950 | 0 | 0 | .00035 |
| 9/10 | 0 | .00048 | .00048 | 0 | 0 | 0 | 0 | 0 | 0 | .01162 | 0 | 0 | 0 |
| 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | .00058 | 0 | 0 | 0 |

n = 20000 (inherited): E10_js_emp .00166/.00465 at 1/4 and 1/2 (E3 .00258, E5 .00286/.00327);
E11_high_1 0 at 1/2, .01078 at 1/4. M = 2000 n = 2000 (G = 50): the arms collapse - E10_js_emp
.03064 at 3/4, .17035 at rho = 1; E11_high_1 0 at 1/2 but .02279-.08769 at rho <= 1/2 and
.04308 at rho = 0. K: every arm p_release = 0 and regret = 0 at n >= 2000 (all 26 K cells),
and every arm equals E2 at n = 200.

## E. Pre-registered predictions (verdicts)

- P1 PASS. 60 T54 cells reproduce every inherited field of `R66_T54_RESULTS.json` (0
  mismatches); 70 cells, ten with n = 10000 at M = 10000.
- P2 PASS. (a) min rho_hat -0.266 at rho = 0, max 1.325/1.639/1.757 at 3/4, 9/10, 1;
  (b) SD .0695-.1664 in all 8 cells; (c) skew > 0 in 7 of 8 (rho = 0 is -0.20); (d) mean - rho
  > 0 in 6 of 8 (exactly the 6 positive cells from 1/8 up, boundary; at rho = 0 and 1/4 it is
  -0.0008 and -0.0003). No projection or truncation of rho_hat.
- P3 PASS. All 20 n = 200 cells: gate_open = 0, every T55 arm equals E2 in p_release and
  regret.
- P4 PASS. c_emp .912/.952/.964 > .85 at 1/4, 3/8, 1/2; c_emp .0035 < .05 at rho = 0; c_df
  .000/.000/.493/.557 < .6; v_boot/v_emp 1.139-1.228 in [1.0, 1.4]; fallback 0.
- P5 PASS (core question: no Pareto win). At H M = 10000 n = 2000 and n = 10000 no arm has
  regret(1/4) <= E3(1/4) + 0.15 (E5(1/4) - E3(1/4)) and regret(1/2) <= E5(1/2). Arms that
  clear the 1/4 bound (E10_js_emp, E10_js_boot, E10_js_df, E11_low_1, E11_low_2, E11_hb at
  n = 2000; also E10_eb_emp at n = 10000) all exceed E5 at 1/2: .00352-.03244 against
  .00239 at n = 10000, .00415-.03244 against .00289 at n = 2000.
- P6 PASS. (a) E10_js_emp .00203/.00415 and E10_js_boot .00175/.00440: 1/4 <= E5 .00286,
  1/2 >= E5 .00289; (b) E10_js_df .03244 >= E2 .00691 at 1/2; (c) E11_low_1 .00074 < E3
  .00203 at 1/4 and .01509 > E5 .00289 at 1/2; (d) E11_high_1 .00013 < E5 at 1/2 and .00995
  > E3 .00203 at 1/4.
- P7 PARTIALLY REFUTED. (a) K n >= 2000: p_release = 0, regret = 0 in every arm PASS;
  (b) K n = 200: every arm equals E2 PASS; (c) H rho = 0, n >= 2000: E10_js_emp and
  E10_js_boot are 0 in all five cells, but E10_eb_emp is .00076 (M = 2000 n = 2000) and
  .00107 (M = 2000 n = 20000) - nonzero, though below E5 .00275/.00183 - and 0 in the
  M = 10000 cells: REFUTED for E10_eb_emp; (d) K n = 10000: p_release = 0 PASS.
- P8 PASS. (a) rho = 3/8 E11_high_2 .00003 < min(E0 .00216, E2 .00218, E3 .00276, E5 .00237);
  (b) rho = 3/8 E10_js_df .00481 and E11_low_1 .00383 > E3 .00276; (c) at 9/10 and 1 the six
  named arms are 0 and E11_low_2 is .00726 at 9/10 (> 0).

## F. Kill criteria K1-K5 (verdicts)

| arm | K1 | K2 mean vs E3 .00174 | K3 1/4 bound (n = 2000 / 10000 / 20000) | K5 3/8 vs .00237 | verdict |
|---|---:|---:|---:|---:|---|
| E10_js_emp | pass | .00109 pass | pass (.00203/.00203/.00166) | .00263 KILL | killed K5 |
| E10_js_boot | pass | .00108 pass | pass (.00175/.00175/.00157) | .00268 KILL | killed K5 |
| E10_js_df | pass | .00425 KILL | pass (0/0/0) | .00481 KILL | killed K2 K5 |
| E10_eb_emp | pass | .00125 pass | .00221 > .00215 KILL at n=2000 | .00263 KILL | killed K3 K5 |
| E11_low_1 | pass | .00257 KILL | pass (.00074/.00074/.00046) | .00383 KILL | killed K2 K5 |
| E11_low_2 | pass | .00781 KILL | pass (.00018/.00028/0) | .00460 KILL | killed K2 K5 |
| E11_high_1 | pass | .00169 pass | .00995/.01151/.01078 KILL | .00073 pass | killed K3 |
| E11_high_2 | pass | .00425 KILL | .01980/.02330/.02174 KILL | .00003 pass | killed K2 K3 |
| E11_hb | pass | .00143 pass | pass (.00175/.00193/.00166) | .00307 KILL | killed K5 |

K1 passes for all nine arms; K4 FAILS: no arm satisfies K3 and regret(1/2) <= E5(1/2) at all
three n. After K1-K5 no T55 arm survives: the E10 shrinkage arms clear K3 (1/4 improves to
.00175-.00203, at or below E3 .00203) but lose 1/2 (.00352-.00440 against E5 .00239-.00289)
and the near-boundary cell 3/8; the E11_high arms win 1/2 and 3/8 decisively (.00013 and
.00003) and lose 1/4 K3; E10_js_df is "release always" (c_df = 0) and fails at 3/8 and 1/2.

## G. Reading (INFERENCE)

- Every T55 arm is a monotone relocation of the same decision statistic (rho_hat against the
  per-row threshold t5): shrinkage toward 0 and the lower-bound rule buy 1/4 with 1/2, the
  upper-bound rule buys 1/2 and 3/8 with 1/4. That is the E3-E5 frontier of T53/T54 again,
  now traced in finer steps; no arm beats the {E3, E5} pair and the oracle E0 (.00203/.00113)
  is untouched. The core answer is NO.
- The distribution-free variance bound is the binding weakness: the Popoviciu range bound
  (9-13x v_emp) collapses the JS factor to 0 at rho <= 1/4 and makes E10_js_df release on
  every row; the bootstrap 95% quantile (1.14-1.23x v_emp) moves rho_hat by 4-10%, a shift
  comparable to the per-row threshold noise it was meant to repair.
- What is left is not the scale of rho_hat but the joint noise of (rho_hat, t5): on the rows
  where E3 and E5 disagree, rho_hat and m2 share the same sample, so a high m2 lowers
  rho_hat and raises the threshold at once. No marginal transform of rho_hat fixes a
  correlation between statistic and boundary; a joint (law, rho) noise model or an external
  design-level boundary is the next lever.

## H. Scope and non-claims

Synthetic; worlds H and K only; two-point laws; dose-1 resets; 70 cells, one seed (T54
streams reused, paired); rho_hat shape, variance inputs and bootstrap are cell-level design
diagnostics, not per-row plug-ins; rho = 1 cost is the frozen-z mixture limit; diagnostics
exploratory; no empirical data, no causal or welfare claim; 2.11 OPEN, all HOLDs remain.

## I. Reproduction

```
ruby ruby/rithm211/r66_t55_study.rb                    # T51 kernel + pure-Ruby probe, 111 s
RITHM_KERNELS=0 ruby ruby/rithm211/r66_t55_study.rb   # pure-Ruby simulator (same rows)
ruby ruby/rithm211/test_r66_t55_rho_noise.rb           # 5 tests, 1198 assertions
ruby ruby/bin/rithm verify                             # 13/13 suites including T55
```
R66_T55_RESULTS.json sha256 3049d0762e7d214c79f67eefb29cab3dba19261aeabd1e6dbb8992f1c316d510.
Parity: seven cells (H/K, M = 2000/10000, n = 200/2000/10000/20000, rho = 1.0) recomputed
under RITHM_KERNELS=0 give JSON strings identical to the stored cells; the full 70-cell
pure-Ruby rerun was not run. No kernel export added (crate unchanged; rithm_t51_cell serves
n = {200, 2000, 20000}, the ten n = 10000 cells are pure Ruby in both runs). Python +0 B.

## J. Next steps

1. The remaining frontier gap is the shared-sample correlation of rho_hat and t5, not the
   marginal scale of rho_hat: a joint (law, rho) noise model, or a fixed design-level boundary
   where the world permits it.
2. Judge future arms against E0 (.00203/.00113 at n = 2000), not only against E5.
3. Empirical data and response drift remain the binding gates.
