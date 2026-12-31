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
