# RITHM-2.11 R66-T55 — rho_hat noise: positive-part James-Stein / empirical-Bayes shrinkage toward rho0 = 0 and multiplier-bootstrap bounds: preregistration (2026-12-31)

Base `WhoSia/RITHM` `main` `24e4964` (T54 handoff). Parents T54 `RITHM_R66_T54_THREE_ZONE_BAND_20261231.md` §E/§H, T53, T52, T51, T50; OPEN, synthetic theory, no participant data. This file is the question, method and refutation rule committed BEFORE the T55 confirmatory run; the result is `RITHM_R66_T55_RHO_NOISE_20261231.md`. Estimator design was explored only on development seed 991001. T55 reuses the public T51/T52/T53/T54 streams (seed 20261232) on the 60 inherited cells (paired) and adds ten probe cells at n = 10000 (M = 10000 only); no T55 value on seed 20261232 was computed before this commit.

## Question

T54 measured that the T53 gate statistic s_hat misses the normal-SD formula (empirical / normal = 1.36-14.34x at n >= 2000) and that none of its 24 arms beats {E3, E5}; it named rho_hat noise as the remaining bottleneck (s_rho .069-.166 at M = 10000; thresholds t5 .342, t3 .401, SD .06 at n = 2000; oracle E0 .00203/.00113 at rho = 1/4, 1/2). DeepSeek 11R proposed two distribution-free corrections: (1) positive-part James-Stein / empirical-Bayes shrinkage toward rho0 = 0 with a distribution-free variance upper bound, (2) a multiplier-bootstrap lower bound with a finite-sample Hoeffding/Bentkus fallback, and five kill criteria. T55 asks: 1. what do the stored rows and the T54 numbers actually say about rho_hat noise (premise check); 2. do the E10 shrinkage arms beat {E2, E3, E5} at M = 10000, n in {200, 2000, 10000}; 3. do the E11 bootstrap-bound arms; 4. does the n = 200 gate_open = 0 defence survive; 5. which arms pass K1-K5.

## Frozen objects

Worlds H and K, (m1, m2) = (2/5, 19/100), u = 4 / 35/11, baseline 33/20, rho*_H = 0.3563377855762418, E0..E6, T51/T52/T53/T54 design (seed 20261232, T = 40 + 2 burn-in, M in {2000, 10000} with 600 / 300 replicates, n in {200, 2000, 20000}) and scan (H rho in {0, 1/8, 1/4, 3/8, 1/2, 3/4, 9/10, 1} (8), K rho in {0, 1/2} (2) -> 60 cells) unchanged. T55 probe: the reset budget n = 10000 at M = 10000 for the same 10 (world, rho) cells -> 10 new cells (pure-Ruby simulator, the T51 kernel guard allows {200, 2000, 20000} only; the ten n = 10000 cells are outside T54); 70 cells in total. The brief wrote n in {200, 2000, 10000}; the T51 frozen reset budgets stay {200, 2000, 20000} and n = 10000 is the added probe.

## New definitions (operationalization of DeepSeek 11R after the premise check)

Per cell, finite rho_hat rows x_1..x_d (d = count; 300 or 600), S2 = sum x_i^2, R = max - min.
- v_emp = (sample SD of x, ddof = 1)^2 (T54 s_rho^2); v_range = (R/2)^2 (Popoviciu distribution-free finite-sample bound); v_boot = 95% quantile of B = 1000 multiplier-bootstrap weighted variances: multipliers w_i = -log(1 - u_i), u_i from Random.new(20261255) fresh per cell, weighted variance sum w_i (x_i - xbar_w)^2 / sum w_i with xbar_w = sum w_i x_i / sum w_i.
- Hoeffding radius z_H = R sqrt(ln(2/delta)/(2d)), delta = 0.05. Bootstrap stable iff d >= 100 and v_boot <= 4 v_emp; otherwise s_used falls back to z_H (fallback count reported). Bentkus's e*exp(-2dt^2/R^2) form is looser than Hoeffding at these d and is not used.
- E10 (James-Stein / empirical-Bayes shrinkage toward rho0 = 0), on gate-open rows only (T53 gate s_hat <= 0.15; gate-closed rows keep the E2 decision unchanged): E10_js_emp / E10_js_boot / E10_js_df use rho' = c x with c = max(0, 1 - (d - 2) v / S2) and v = v_emp / v_boot / v_range; E10_eb_emp is the per-row positive-part EB rho' = x max(0, 1 - v_emp/x^2). Decision release_from_law(L5, rho') where L5 is the T53 E5 law (boundary_from_m1_u(m1, u) when feasible, else the E2 law).
- E11 (multiplier-bootstrap bound, s_used = sqrt(v_boot) or z_H on fallback), gate-open rows only: E11_low_1 / E11_low_2 release_from_law(L5, x - kappa s_used), kappa = 1 / 2 (lower bound not above the boundary -> release, DeepSeek's gate complement); E11_high_1 / E11_high_2 release_from_law(L5, x + kappa s_used) (upper bound below the boundary); E11_hb is DeepSeek's max(lower bounds): rho' = x - min(s_used, z_H).
- 9 T55 arms. Every arm inherits the T53 gate, so every arm equals E2 at n = 200 (gate_open = 0 there).

## Premise check (FACT, from T54 JSON and the code)

- The 1.36-14.34x ratio is the empirical SD of s_hat over s_hat/sqrt(2(n - 1)) (T54 band.normal_ratio), a law-inversion quantity, not a variance of rho_hat; rho_hat's empirical SD is T54 band.s_rho .069-.166 at M = 10000.
- rho_hat = (1 - s)^2 l_hat/v_hat is not projected or truncated (clamp [0, 0.999] lives only inside release_from_law); its raw range is checked in P2(a).
- The 24 T54 arms are decision rules on the same 300 rows, not 24 independent coordinates; James-Stein d = 24 cannot be imported. T55 uses the d finite replicate estimates of one cell as the JS vector, and adds the single-coordinate positive-part EB (E10_eb_emp).
- The release boundary is rho*_H = 0.3563, not rho0 = 0: exact release_right is True only for rho in {0, 1/8, 1/4} of the scan, so shrinkage toward 0 is a bias toward release.
- A per-row multiplier bootstrap of rho_hat is not computable from the stored rows (the gate series behind l_hat, v_hat are not in the row record); the bootstrap here is over the d replicate estimates of a cell, and Hoeffding/Bentkus apply to sample means of bounded draws (radius z_H only).

## Pre-registered predictions

- P1 (identity): in the 60 T54 cells every inherited field (world, M, rho, n, reps, C_full_true, C_full_decimal, release_is_right, rho_sd_sqrtM, O3_E0_disagreements, E0, E1, E2, O1, O2, E3, E4, E5, E6, diag, branch, t53, threshold where present) equals `R66_T54_RESULTS.json`; 70 cells, 10 with n = 10000 (M = 10000).
- P2 (rho_hat shape, H M = 10000 n = 2000): (a) min rho_hat < 0 in the rho = 0 cell and max rho_hat > 1 in at least one of rho in {3/4, 9/10, 1}; (b) sample SD in [0.05, 0.20] in all 8 rho cells; (c) sample skewness > 0 in at least 6 of 8 cells; (d) mean - rho > 0 in at least 6 of 8 cells.
- P3 (n = 200 defence, K1): all 20 n = 200 cells have t53 gate_open = 0 and every T55 arm equals E2 exactly in p_release and regret.
- P4 (shrinkage factors, H M = 10000 n = 2000): c_emp > 0.85 for rho in {1/4, 3/8, 1/2}; c_emp < 0.05 in rho = 0; c_df < 0.6 for rho in {1/8, 1/4, 3/8, 1/2}; v_boot/v_emp in [1.0, 1.4] in all 8 cells; fallback count 0.
- P5 (core, no Pareto win at H M = 10000, n = 2000 and n = 10000): no T55 arm satisfies both regret(1/4) <= regret(E3; 1/4) + 0.15 (regret(E5; 1/4) - regret(E3; 1/4)) and regret(1/2) <= regret(E5; 1/2).
- P6 (direction, H M = 10000 n = 2000): (a) E10_js_emp and E10_js_boot have regret(1/4) <= regret(E5; 1/4) and regret(1/2) >= regret(E5; 1/2); (b) E10_js_df has regret(1/2) >= regret(E2; 1/2); (c) E11_low_1 has regret(1/4) < regret(E3; 1/4) and regret(1/2) > regret(E5; 1/2); (d) E11_high_1 has regret(1/2) < regret(E5; 1/2) and regret(1/4) > regret(E3; 1/4).
- P7 (negative controls): (a) K cells n >= 2000: every T55 arm p_release = 0 and regret = 0; (b) K n = 200: every arm equals E2; (c) H rho = 0 cells n >= 2000: E10_js_emp, E10_js_boot, E10_eb_emp regret = 0; (d) K n = 10000 cell: every arm p_release = 0.
- P8 (boundary and far cells, H M = 10000 n = 2000): (a) at rho = 3/8 E11_high_2 regret < min(E0, E2, E3, E5); (b) at rho = 3/8 E10_js_df and E11_low_1 regret > regret(E3; 3/8); (c) at rho in {9/10, 1} E10_js_emp, E10_js_boot, E10_eb_emp, E11_high_1, E11_high_2, E11_hb regret = 0, and E11_low_2 regret > 0 in at least one of the two.

## Kill criteria (DeepSeek 11R K1-K5, adapted to the T54 decision framework)

- K1 (n = 200 defence): an arm with gate_open > 0 in any n = 200 cell, or differing from E2 in any n = 200 cell, is killed.
- K2 (pooled vs E3): an arm is killed if its mean regret over the 8 H cells x n in {2000, 10000, 20000} at M = 10000 exceeds E3's mean.
- K3 (rho = 1/4 price): an arm is killed if at H M = 10000 and any n in {2000, 10000, 20000} its regret(1/4) exceeds regret(E3; 1/4) + 0.15 (regret(E5; 1/4) - regret(E3; 1/4)).
- K4 (Pareto count): the T55 family fails if no arm satisfies K3 and regret(1/2) <= regret(E5; 1/2) at all three n in {2000, 10000, 20000}, H M = 10000.
- K5 (boundary proximity): at H M = 10000 n = 2000 the nearest scan cell to rho*_H is rho = 3/8 (|rho - rho*_H| = 0.0187); an arm is killed if its regret(3/8) exceeds max(regret(E2; 3/8), regret(E5; 3/8)).

Refutation rule: each prediction is reported PASS / REFUTED / PARTIALLY REFUTED with the numbers; no prediction, arm, bound or threshold is changed after the run. Stopping rule: one confirmatory run on seed 20261232 and the 70-cell design; failing predictions are reported as they are. Synthetic only; no causal, welfare or empirical claim.
