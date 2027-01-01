# RITHM-2.11 R66-T57 — threshold bias of the interior law at rho = 1/4, pooled three-moment boundary and interior-threshold shrinkage: preregistration (2027-01-02)

Base `WhoSia/RITHM` `main` `4854575` (T56 receipt). Parents T56 `RITHM_R66_T56_JOINT_NOISE_20270101.md` §F/§G/§K, T55, T54, T53, T52, T51, T50; OPEN, synthetic theory, no participant data. This file is the question, method and refutation rule committed BEFORE the T57 confirmatory run; the result is `RITHM_R66_T57_THRESHOLD_BIAS_20270102.md`.

Disclosure. (a) The stored `R66_T56_RESULTS.json` (seed 20261232) is public and was re-read for the K3 audit below. (b) Before this commit one exploratory diagnostic read of confirmatory seed 20261232 happened: H M = 10000 rho in {1/4, 3/8, 1/2}, n in {2000, 20000}: mean/SD of the interior-law threshold t3 and anchor threshold t5, the share above rho*_H, and the E0/E3 flip counts at rho = 1/4 n = 20000 (A = 8, B = 3). No T57 arm value on seed 20261232 was computed before this commit; arm directions and the prediction ranges were set on development seed 991002 (frontier H M = 10000 cells n in {2000, 20000}).

## Question

T56 left the rho = 1/4 cell unexplained: E3 (the T52 (m1, u)-anchored boundary law on the projection branch, E2 on interior rows) beat the exact boundary E0 by 8 and 5 wrong rows at n = 10000 and 20000, and its K3 then killed every E12 arm. T57 asks: (1) why does E3 beat E0 at rho = 1/4 — is its threshold t3 carried by information or by a level bias? (2) Do the two T56 §K remedies beat the frontier: E14_lambda shrinks the interior threshold t3 toward the pooled boundary t_pool (E12 shrank t5 only), E15 uses the pooled three-moment boundary t_pool3 from the gate-open means of (m1, m2, u)? (3) Is the original K3 at rho = 1/4 a valid gate when the oracle boundary rule E0 itself is evaluated against it?

## Frozen objects

Worlds H and K, (m1, m2) = (2/5, 19/100), u = 4 / 35/11, baseline 33/20, rho*_H = 0.3563377855762418, E0..E6 and the T56 70-cell frame unchanged: seed 20261232, T = 40 + 2 burn-in, M in {2000, 10000} with 600 / 300 replicates, reset budgets n in {200, 2000, 20000} plus the probe n = 10000 at M = 10000, H rho in {0, 1/8, 1/4, 3/8, 1/2, 3/4, 9/10, 1}, K rho in {0, 1/2}. No new cell and no simulator change: the T51 kernel serves n in {200, 2000, 20000}; n = 10000 and rho = 1.0 use the pure-Ruby T50 simulator.

## New definitions (pre-registered)

Per cell rows [m1, m2, x, u] as in T56: gate open iff s_hat(e2, n) <= 0.15; d2, d3, d5 the E2, E3, E5 decisions; interior iff the unconstrained two-point fit from (m1, m2, u) is feasible; t5 = threshold of L5 on gate-open rows; t3 = threshold of the E3 law on gate-open interior rows (T52 24-step bisection, nil when no crossing).

- Bias diagnostics (`bias57`): on gate-open rows with finite t5: t5_rows, mean_t5, b5 = mean_t5 - rho*_H, sd_t5, frac_t5_above_star; on gate-open interior rows with finite t3: t3_rows, mean_t3, b3 = mean_t3 - rho*_H, sd_t3, frac_t3_above_star, frac_t3_above_pool = share with t3 > t_pool; e0 = (x finite and x < rho*_H); flip_a = #{e0 wrong and d3 right}, flip_b = #{e0 right and d3 wrong}, flip_net = flip_a - flip_b, flip_a_interior / flip_b_interior the subsets with interior = true, e0_wrong, e3_wrong. Identity: flip_net = e0_wrong - e3_wrong always.
- Pooled three-moment boundary t_pool3 (`pool3`): means of m1, m2, u over the cell's gate-open rows; law = T50 E2 boundary projection invert_boundary(mean m1, mean m2, mean u); t_pool3 = release_threshold of that law. status: 'undefined' (no gate-open row), 'no_crossing' (threshold nil), 'ok' (finite).
- E14_lambda (4 arms E14_0.25, E14_0.5, E14_0.75, E14_1.0): gate-closed rows keep d2; gate-open interior rows with finite x, t3 and t_pool release iff x < (1 - lambda) t3 + lambda t_pool; every other gate-open row keeps d3.
- E15 (1 arm): gate-closed rows keep d2; gate-open rows with finite x and t_pool3 release iff x < t_pool3; other gate-open rows keep d5.
- 5 T57 arms, all inheriting the T53 gate (every arm equals E2 at n = 200).
- K3 audit on the stored T56 JSON (no simulation): original K3 bound at rho = 1/4 per n is E3 + 0.15 (E5 - E3); recalibrated K3' bound is E0 + 0.15 max(0, E5 - E0); an arm passes K3/K3' when its 1/4 regret is <= the bound at all three n in {2000, 10000, 20000}; K1 (n = 200 equals E2), K2 (K cells n >= 2000 zero release), the 1/2 condition (regret(1/2) <= E5(1/2) at all three n) and K5 (3/8 n = 2000 <= max(E2, E5)) are read unchanged.

## Pre-registered predictions

- P0 (identity): in all 70 T57 cells every inherited T56 field (world, M, rho, n, reps, C_full_true, C_full_decimal, release_is_right, rho_sd_sqrtM, O3_E0_disagreements, E0, E1, E2, O1, O2, E3, E4, E5, E6, diag, branch, t53, threshold where present, rho_stats, arms, joint, pool, arms_t56) equals `R66_T56_RESULTS.json`.
- P1 (threshold bias, H M = 10000, 8 rho x 3 n = 24 cells): (a) b3 > 0 in every cell with t3_rows >= 50; (b) b3 in [0.02, 0.12] in the 9 frontier cells (rho in {1/4, 3/8, 1/2} x n in {2000, 10000, 20000}); (c) |b5| <= 0.010 in all 24 cells; (d) |b3| > |b5| in all 24.
- P2 (frontier shares, same 9 cells): frac_t3_above_star >= 0.70 in all 9; frac_t3_above_pool >= 0.70 in all 9; frac_t5_above_star in [0.35, 0.65] in all 9.
- P3 (flip decomposition, H M = 10000 rho = 1/4): at n = 10000 flip_a - flip_b = 8 with flip_a > flip_b; at n = 20000 flip_a - flip_b = 5 with flip_a > flip_b (equals the stored E0 minus E3 wrong rows, 39 - 31 and 33 - 28).
- P4 (pool3 calibration): (a) in all 24 H M = 10000 cells pool3 status 'ok' and |t_pool3 - rho*_H| <= 0.01; (b) mean |t_pool3 - rho*_H| <= mean |t_pool - rho*_H| over the 24 (t_pool from the stored T56 pool field); (c) all 10 K cells n >= 2000 status 'no_crossing'; all 20 n = 200 cells 'undefined'.
- P5 (arm direction, H M = 10000, n in {10000, 20000}): at rho = 1/2 regret(E14_1.0) <= regret(E5) and regret(E15) <= regret(E5); at rho = 3/8 regret(E14_1.0) <= regret(E3) and regret(E15) <= regret(E3); at rho = 1/4 regret(E14_1.0) >= regret(E3) and regret(E15) >= regret(E3).
- P6 (K3 audit, stored T56 JSON): the original K3 bound at rho = 1/4 is below E0's own regret at n = 10000 and n = 20000, so E0 fails the original K3; under K3' the survivors of K1-K5 on the stored T56 JSON are exactly E12_0.75 and E12_1.0.
- P7 (T57 verdict): no T57 arm survives K1-K5 under the original K3 (at 1/4 the E14/E15 family sits at E0-level regret, above the original bound at n = 10000 and n = 20000), and the predicted verdict under the recalibrated gate is NEGATIVE: E14_0.25 / E14_0.5 fail the 1/2 condition, E14_0.75 fails K3' at n = 2000, and E14_1.0 / E15 sit within one wrong row of E0 at rho = 1/4 where the K3' bound equals E0 at n = 10000 and n = 20000, so at least one of them fails K3'.

## Kill criteria and verdict rule

- K1 (n = 200 defence): an arm with gate_open > 0 in any n = 200 cell, or differing from E2 there, is killed.
- K2 (K negative control): an arm with any p_release > 0 or regret > 0 on a K cell with n >= 2000 is killed.
- K3 (original T56): killed if regret(1/4) > E3 + 0.15 (E5 - E3) at any n in {2000, 10000, 20000} (H M = 10000).
- K3' (recalibrated): killed if regret(1/4) > E0 + 0.15 max(0, E5 - E0) at any n in {2000, 10000, 20000} (H M = 10000).
- K5 (boundary proximity): at H M = 10000 n = 2000 killed if regret(3/8) > max(regret(E2; 3/8), regret(E5; 3/8)).
- Gate (recalibrated): an arm survives when it passes K1, K2, K5, K3' at all three n and has regret(1/2) <= regret(E5; 1/2) at all three n.
- Verdict: PASS when at least one T57 arm survives the recalibrated gate; MIXED when none survives but one T57 arm has frontier mean regret (9 frontier cells) below E12_1.0's; NEGATIVE otherwise. Every prediction is reported PASS / REFUTED / PARTIALLY REFUTED with numbers; no prediction, arm, grid value or threshold is changed after this commit. One confirmatory run on seed 20261232 and the 70-cell frame; synthetic only; no causal, welfare or empirical claim.
