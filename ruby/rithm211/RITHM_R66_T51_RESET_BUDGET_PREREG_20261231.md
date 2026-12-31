# RITHM-2.11 R66-T51 — Reset-budget sweep for the combined fiber estimator: baseline-moment vs reset-budget noise crossover and the E2 boundary-consistent projection: preregistration (2026-12-31)

Base `WhoSia/RITHM` `main` `54fd815` (T50 handoff). Parents T50
`RITHM_R66_T50_BOUNDARY_PROJECTION_20261231.md` §E.3 and scope ("dose-1 resets with n = 2000
only; n = 200 / 20000 not re-run"), T49 §B-C, T48/T47/T46/T45/T43 fiber. OPEN, synthetic theory,
no participant data. This file is the question, method and refutation rule committed BEFORE the
confirmatory simulation; the result goes to `RITHM_R66_T51_RESET_BUDGET_20261231.md`.

## Question

T50 fixed the dose-1 reset budget at n = 2000 and left n in {200, 20000} untested. T51 sweeps
n in {200, 2000, 20000} over T50's worlds H and K, rho cells and M in {2000, 10000}:

1. Where does baseline-moment (m1, m2) noise dominate the release decision and where does
   reset-budget noise in u_hat dominate? Does the n = 2000 slice reproduce T50 exactly?
2. Does the E2 boundary-consistent projection still dominate (or fail) E1 at small n = 200 and
   large n = 20000?

## Frozen exact objects (FACT, computed before the simulation)

Worlds H and K, their common moments (m1, m2) = (2/5, 19/100), u = 4 (H) and 35/11 (K), baseline
cost 33/20, rho*_H = 0.3563377855762418 and the exact C_full(rho; 1) table are unchanged from T50.

Reset-budget variance (exact, per replicate): a snapshot draws Q ~ mu and two independent
switches with probability s/Q. Per-snapshot switch-count variance is 18/25 (H: 1/4 at Q = 1/10
with p = 1, 3/4 at Q = 1/2 with p = 1/5) and 819/1694 (K: 3/7 at Q = 1/5 with p = 1/2, 4/7 at
Q = 11/20 with p = 2/11). Since u_hat = switches/(2 n s), Var(u_hat) = c_w / n with
c_H = 18 and c_K = 2925/242 = 12.0868, i.e. SD(u_hat) = sqrt(c_w / n):

| world | n = 200 | n = 2000 | n = 20000 |
|---|---:|---:|---:|
| H | 0.3000 | 0.09487 | 0.03000 |
| K | 0.2458 | 0.07774 | 0.02458 |

Release region in u at the exact baseline moments (2/5, 19/100), pre-computed on the frozen
`R66T50Invert` / `R66T50Cost` code (E1 = E2 before projection):
- rho = 0: u in [3.4467602701, infinity); rho = 1/4: E1 u in [3.7190599625, 5.2220680487],
  E2 u in [3.7190599625, infinity) (the boundary branch returns H exactly for u > 4);
  rho = 1/2, 9/10 and K rho = 1/2: empty (no u releases at exact moments).
Gap from the true u to the nearest release boundary and the single-threshold crossover
n* = c_w / gap^2 where SD(u_hat) equals that gap:
- H rho = 0: gap 0.55324 (u < 3.44676), n* = 58.8; SD/gap = 0.542 / 0.171 / 0.054.
- H rho = 1/4: gap 0.28094 (u < 3.71906), n* = 228.1; SD/gap = 1.068 / 0.338 / 0.107.
- K rho = 0: gap 0.26494 (u > 3.44676), n* = 172.2; SD/gap = 0.928 / 0.293 / 0.093.
(SD/gap listed at n = 200 / 2000 / 20000.) At exact moments the reset budget is comparable to the
decision gap at n = 200 and below it from n = 2000 on; the sweep brackets the crossing.

## Estimators and design (frozen, identical to T50)

E0 (assume H), E1 (T49 combined, q-clipping), E2 (T50 boundary-consistent projection), O1 (oracle
(m1, m2), estimated u), O2 (oracle u, estimated (m1, m2)), O3 (all oracle), the release rule and
the regret definition (|C_full(rho_true; mu_true) - 33/20| when the decision is wrong, else 0)
are exactly T50 `R66T50Estimators` / `R66T50Invert`; NaN rho_hat never releases.

36 cells: world H rho in {0, 1/4, 1/2, 9/10} and world K rho in {0, 1/2} x M in {2000, 10000}
(groups = M/40, T = 40 scoring periods plus two burn-in) x n in {200, 2000, 20000}. Replicates
600 (M = 2000) and 300 (M = 10000); seed 20261232 with a fresh native Ruby MT19937
`Random.new(seed)` stream per cell; draw order and summation order exactly as T50
`r66_t50_sim.rb`, with only reset_n changed (n reset snapshots appended per replicate after the
baseline statistics). The n = 2000 slice therefore re-runs the T50 cells on the same streams.

Exploratory diagnostics (reported, no verdict): mean and SD of u_hat against the exact SD;
per-replicate boundary threshold u_B(m1_hat, m2_hat) = w/s + (1 - w)/q2 of the boundary fit
q2 = (m2 - s^2)/(m1 - s) - s, w = (q2 - m1)/(q2 - s), valid when s < q2 <= 1 and 0 <= w <= 1;
its SD sigma_B over valid replicates; crossing fraction P(u_hat > u_B); and the empirical
crossover n_cross = c_w / sigma_B^2.

## Pre-registered predictions

- P1 (T50 slice identity). The twelve n = 2000 cells reproduce `R66_T50_RESULTS.json` exactly:
  same rho_sd_sqrtM, projected fractions, O3 disagreements and E0/E1/E2/O1/O2 p_release and
  regret for the matched (world, M, rho).
- P2 (H-side floor does not shrink with reset budget). At H, M = 10000: (a) E1 regret >= 0.004
  at rho in {0, 1/4, 1/2} in every n; (b) the mean of E1 regret over rho in {0, 1/4, 1/2} at
  n = 20000 is >= 0.75 x the same mean at n = 200; (c) E1 regret - E0 regret >= 0.002 in each of
  the nine (n, rho) cells with rho in {0, 1/4, 1/2}.
- P3 (K false release is reset-budget noise; crossing between 200 and 2000). At K, M = 10000,
  rho = 0: P_E1(release) >= 0.05 at n = 200, <= 0.05 at n = 2000, <= 0.02 at n = 20000, and
  P(200) - P(20000) >= 0.04. At K, M = 2000, rho = 0: P_E1(release) >= 0.05 at n = 200 and
  <= 0.02 at n = 20000. At K, M = 10000, rho = 1/2: P_E1(release) <= 0.03 at every n.
- P4 (reset-noise decomposition at K). At K, M = 10000, rho = 0: (a) O1 regret >= 0.6 x E1
  regret at n = 200; (b) O1 regret <= 0.003 at n = 20000; (c) O2 P(release) <= 0.02 and O2
  regret <= 0.002 at every n.
- P5 (baseline-noise dominance at H). At H, M = 10000: (a) O2 regret >= O1 regret at
  rho in {0, 1/4} for every n; (b) at n = 20000, O2 regret >= 0.7 x E1 regret at
  rho in {0, 1/4}; (c) O1 regret at n = 20000 <= 0.5 x O1 regret at n = 200 at rho in {0, 1/4}.
- P6 (E2 across n). (a) In all 36 cells E2 regret <= E1 regret + 0.002. (b) At H, M = 10000,
  rho = 0: E2 regret <= E1 regret - 0.0005 at n = 200, 2000 and 20000. (c) The mean over H
  rho in {0, 1/4, 1/2} of E2 regret is below the E1 mean at n = 200 and n = 2000, and
  <= the E1 mean + 0.001 at n = 20000. (d) At K, M = 10000, rho = 0:
  |P_E2(release) - P_E1(release)| <= 0.02 at every n.
- P7 (K fix at large n). At n = 20000, K (both M, rho in {0, 1/2}): E1 and E2 P(release) <= 0.02.

Refutation rule: each prediction is reported PASS / REFUTED / PARTIALLY REFUTED with the numbers;
no prediction, estimator, design or threshold is changed after the run. Stopping rule: one
confirmatory run on the frozen seed and design; failing predictions are reported as they are,
with no extension of replicates or cells in this study (a follow-up would be a new numbered
study). Synthetic only; no causal, welfare-at-collective-level or empirical claim.
