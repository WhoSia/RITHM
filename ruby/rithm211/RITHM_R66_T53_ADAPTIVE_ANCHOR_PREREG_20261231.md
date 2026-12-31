# RITHM-2.11 R66-T53 — Adaptive Boundary-Priority Anchor for the Combined Fiber Estimator: Does an Estimated-SD Gate plus an Interior-Branch Anchor Remove the T52 rho = 1/2 Loss and the n = 200 Failure? preregistration (2026-12-31)

Base `WhoSia/RITHM` `main` `74fe6f3` (T52 handoff). Parents T52
`RITHM_R66_T52_ANCHORED_BOUNDARY_20261231.md` §D/§G, T51, T50 §G.1, T49; T48/T47/T46/T45/T43
fiber. OPEN, synthetic theory, no participant data. This file is the question, method and
refutation rule committed BEFORE the T53 confirmatory run; the result is
`RITHM_R66_T53_ADAPTIVE_ANCHOR_20261231.md`. The estimator design was explored only on
development seed 991001. T53 reuses the public T52 streams (seed 20261232) so its
E0/E1/E2/O1/O2/E3/E4 slice is paired; no E5/E6 value on seed 20261232 was computed before
this commit.

## Question

T52 left two open costs of the reset-anchored boundary fit E3: (i) at rho = 1/2 E3 loses
+.0005 to +.0016 to E2 because the anchored boundary law's noisy threshold and high-u band
add false releases, and (ii) at n = 200 (SD(u_hat) ~ 0.3) the exact high-u release band fires
(.00515 -> .01018 at H M = 10000 rho = 1/2), while 54-65 of the remaining rho = 1/2 errors
sit on the non-projection interior branch where E3 = E2. T53 asks:

1. Does an estimated-SD precision gate that returns to E2 when the reset moment is too
   noisy, plus a boundary-priority anchored fit applied to the interior branch as well
   (E5), pass the pre-registered predictions (P1-P7)?
2. Where are the boundary conditions: when must the estimator return to E2, and where does
   E3 (or the gated T52 anchor E6) remain strictly better than E5?
## Frozen objects and new definitions

Worlds H and K, (m1, m2) = (2/5, 19/100), u = 4 (H) and 35/11 (K), baseline cost 33/20,
rho*_H = 0.3563377855762418, E0/E1/E2/O1/O2/O3, T52 E3/E4 and the T51/T52 36-cell design
(seed 20261232, periods 40 + 2 burn-in, M in {2000, 10000} with 600 / 300 replicates, n in
{200, 2000, 20000}, H rho in {0, 1/4, 1/2, 9/10}, K rho in {0, 1/2}) are unchanged.

Estimated anchor SD. For a law L = [[q_1..q_k], [w_1..w_k]] and reset budget n, with
s = 1/10, p_i = s / q_i, mu = sum w_i p_i, nu = sum w_i p_i^2:
  s_hat(L, n)^2 = [ (mu - nu)/2 + max(nu - mu^2, 0) ] / (n s^2).
(Each reset draws q ~ w and two correlated Bernoulli(s/q) switches; s_hat is the plug-in
SD of u_hat from only the row's own fitted law and n.)

Precision gate. g(L, n) = 1 when s_hat(L, n) <= c with c = 0.15, else 0.

E5 (precision-gated boundary-priority anchored fit). Compute L2 = E2(m1, m2, u). If
g(L2, n) = 0 return L2 unchanged (E5 = E2). Else let A = the T52 (m1, u) anchored boundary
law boundary_from_m1_u(m1, u) (q2 = (m1 - s)/(1 - s u), a = (m1 - s)/(q2 - s), w = 1 - a;
accepted iff 1 - s u > 0, s < q2 <= 1, 0 <= a <= 1); if A exists return A (projected flag
true) on every branch - the projection branch as in E3 and the non-projection (interior)
branch as well - and otherwise return L2.

E6 (precision-gated T52 anchor, "E3_n"). If g(L2, n) = 0 return L2; else return E3 (T52:
anchored boundary on the projection branch only, E2 otherwise).

Exact facts (computed before the simulation):
- At the exact H moments and u = 4, A = H exactly (q2 = 1/2, w = 1/4; threshold rho*_H).
- At the exact K moments u = 35/11, A = [[1/10, 11/25], [2/17, 15/17]] (q2 = 0.44,
  a = 15/17) and its full-release cost exceeds 33/20 at rho = 0 (1.735871), so its exact
  release region is empty at rho in {0, 1/4, 1/2, 9/10}: the K negative control is not
  broken by the interior anchor at the exact moments.
- s_hat at the exact laws: H 0.30 / 0.094868 / 0.030 and K 0.245833 / 0.077739 / 0.024583
  at n = 200 / 2000 / 20000; c = 0.15 closes the gate at n = 200 and opens it at n >= 2000
  for both worlds (dev-seed n = 200 rows: min s_hat 0.2106).
- Exact-moment E5 release regions in u at H: rho = 0 [3.5556, inf), rho = 1/4
  [3.8442, inf), rho = 1/2 [4.2548, 7], rho = 9/10 [5.4377, 7]; for u > 7 the anchor is
  infeasible and E5 falls back to E2 = H. Below u = 3.5556 the anchored law is infeasible
  or non-releasing, so the E5 threshold curve is non-monotone at the low-u end.

## Design

Same 36 cells and streams as T52 (seed 20261232); E5 and E6 are evaluated on the same rows
as T52 (paired), with the T52 slice reproduced exactly. Per-cell fields: E5 and E6 summaries
(p_release, p_wrong, regret, projected), gate_open count, anchor-feasible and interior-
anchored counts, wrong split (boundary branch vs other branch) for E2/E3/E5, and the
unchanged T52 diag/branch/threshold fields. New diagnostics are reported, not judged.

## Pre-registered predictions

- P1 (T52 slice identity). In all 36 cells rho_sd_sqrtM, O3_E0_disagreements, the
  E0/E1/E2/O1/O2/E3/E4 summaries, diag, branch and (H M = 10000) threshold equal
  `R66_T52_RESULTS.json` exactly.
- P2 (n = 200 gate returns to E2). In all 12 n = 200 cells gate_open = 0 and E5 and E6
  equal E2 exactly in p_release and regret (so H M = 10000 rho = 1/2 E5 regret = .00515,
  not E3's .01018).
- P3 (rho = 1/2 loss resolved; the gate alone is not enough). (a) In all four H rho = 1/2
  cells with n >= 2000 E5 regret <= 0.85 x E2 regret (bounds M = 10000: .0058775 /
  .0070530; M = 2000: .0109535 / .0097246). (b) E6 (= E3 there) regret >= E2 regret in all
  four of those cells.
- P4 (H M = 10000 floor below E3). At H M = 10000 the mean over rho in {0, 1/4, 1/2} of E5
  regret is <= 0.50 x the E2 mean at n = 2000 (bound .0029511; E3 .0032318) and at
  n = 20000 (bound .0032478; E3 .0037931).
- P5 (E3-superior region retained: rho = 0 and 1/4). In all eight H cells with rho in
  {0, 1/4}, n >= 2000 E5 regret <= 0.80 x E2 regret (bounds M = 10000: .0024442 /
  .0026886 / .0061892 / .0062629; M = 2000: .0167429 / .0189427 / .0094680 / .0096522).
- P6 (negative controls). (a) In all eight K cells with n >= 2000 E5 p_release = 0 and
  regret = 0. (b) At H rho = 9/10 E5 regret <= .001 at M = 10000 (both n) and <= 0.50 x E2
  at M = 2000 (bounds .0054447 / .0055657).
- P7 (boundary-condition crossover, H M = 10000, n in {2000, 20000}). (a) rho = 1/2: E5
  wrong count < E3 wrong count. (b) rho = 1/4: E3 regret < E5 regret (E3 remains strictly
  better where the interior anchor pays a small price).

Refutation rule: each prediction is reported PASS / REFUTED / PARTIALLY REFUTED with the
numbers; no prediction, estimator, design or threshold is changed after the run. Stopping
rule: one confirmatory run on the frozen seed and design; failing predictions are reported
as they are. Synthetic only; no causal, welfare or empirical claim.
