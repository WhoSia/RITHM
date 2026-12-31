# RITHM-2.11 R66-T52 — Reset-Anchored Boundary Fit for the Combined Fiber Estimator: Does Using the Reset Moment on the Projected Branch Remove the T51 H-Side Floor? preregistration (2026-12-31)

Base `WhoSia/RITHM` `main` `026501a` (T51 handoff). Parents T51 `RITHM_R66_T51_RESET_BUDGET_20261231.md`
§D and scope, T50 §G.1 ("joint moment-weighted boundary fit matching (m1, m2, u) instead of
dropping u on the boundary"), T49 §B-C, T48/T47/T46/T45/T43 fiber. OPEN, synthetic theory, no
participant data. This file is the question, method and refutation rule committed BEFORE the
confirmatory simulation; the result is `RITHM_R66_T52_ANCHORED_BOUNDARY_20261231.md`. The design
was explored only on development seed 991001; no confirmatory-seed 20261232 row was inspected for E3/E4.

## Question

T51 showed that at M = 10000 the baseline-moment (m1, m2) noise is the H-side floor at every
reset budget n in {200, 2000, 20000}, and that E2's boundary projection (if q1 < s, set
q1 = s and re-solve (q2, w) from the baseline moments) only partly removes it. On the
projected branch E2 drops the reset moment u_hat even though by n >= 2000 u_hat is the most
precise moment. T52 asks:

1. If the projected branch is instead anchored on the reset moment u — the boundary law
   q1 = s fitted from (m1, u) [E3] or from (m2, u) [E4] — does the H-side floor fall below
   E2 at n in {2000, 20000}, and on which rho does the anchor trade off?
2. Is E2's projected-branch release threshold biased below rho*_H while the anchored fits
   recover it, and where does the remaining wrong-decision mass live?
3. Negative controls: with n = 200 (reset SD comparable to the baseline boundary noise) the
   anchor should lose at rho = 1/2; at K for n >= 2000 no false release is introduced.

## Frozen exact objects and definitions (FACT, computed before the simulation)

Worlds H and K, moments (m1, m2) = (2/5, 19/100), u = 4 (H) and 35/11 (K), baseline cost
33/20, rho*_H = 0.3563377855762418, the T50 estimators E0/E1/E2/O1/O2/O3 and the T51 design
(seed 20261232, periods 40 + 2 burn-in, M in {2000, 10000} with 600 / 300 replicates, n in
{200, 2000, 20000}, H rho in {0, 1/4, 1/2, 9/10}, K rho in {0, 1/2}, 36 cells) are unchanged.

Projection branch (all estimators): the unconstrained solution from (m1, m2, u) has q1 < s and m1 > s.

E3 (m1-u anchored): if the unconstrained solution is feasible (T50 E2 feasibility:
q1 >= s, q2 <= 1, q2 - q1 > 1e-12, 0 <= w <= 1) use it; else on the projection branch solve
  q2 = (m1 - s) / (1 - s u),   a = (m1 - s) / (q2 - s),   w = 1 - a,
accepting only 1 - s u > 0, s < q2 <= 1 and 0 <= a <= 1, law [[s, w], [q2, a]]; otherwise
fall back to E2's boundary fit from (m1, m2) and then to T49's rule.
E4 (m2-u anchored): same rule, but on the projection branch with
  x = (m2 - s^2) / (1 - s u),   q2 = (-s + sqrt(s^2 + 4 x)) / 2,
  a = (m2 - s^2) / ((q2 - s) (q2 + s)),   w = 1 - a,
accepting 1 - s u > 0, s < q2 <= 1 and 0 <= a <= 1; same fallbacks as E3.
Every E3/E4 failure falls back to E2 unchanged, so E3 = E4 = E2 whenever the projection
branch is not reached or the anchored fit is infeasible.

Exact facts at the exact moments (2/5, 19/100, 4):
- E3 and E4 return H exactly: q2 = 1/2, w = 1/4 (b13 = b23 = H).
- Anchored fits are feasible for u in [5/2, 7] (E3; upper edge q2 = 1) and
  u in [2.2941573387, 92/11 = 8.3636363636] (E4).
- T51 exact-moment release regions in u stand: rho = 0 E1/E2 [3.4467602701, inf); rho = 1/4
  E1 [3.7190599625, 5.2220680487], E2 [3.7190599625, inf); rho = 1/2, 9/10 E2 empty.
- E3/E4 keep the rho = 0 and 1/4 regions unchanged and open bounded high-u release bands
  at rho = 1/2 and 9/10 that E2 lacks: E3 [4.2547692281, 7) and [5.4377127882, 7), E4
  [4.2267125199, 8.3636363636) and [5.1404655489, 8.3636363636). Above the feasibility edge
  the anchor is infeasible and falls back to E2 = H (no release). Predicted trade-off: the
  anchor buys rho = 0, 1/4 accuracy at the price of false releases when u_hat is high.

## Design (frozen)

Same 36 cells and streams as T51: seed 20261232, fresh native Ruby MT19937 stream per cell,
draw and summation order of `r66_t50_sim.rb` / `rithm_t51_cell`; E0/E1/E2/O1/O2/O3 and the
T51 diagnostics run on exactly the T51 rows, so the T51 slice is reproduced. E3 and E4 are
evaluated on the same rows (paired). New diagnostics (reported, no verdict): branch class per
row (projection branch or not), per-estimator wrong counts per branch, boundary-branch
"law-only" wrong counts (decision at rho_true instead of rho_hat), anchor fallback count, and
for H M = 10000 the mean/SD of the implied release threshold rho*(law) on boundary rows.

## Pre-registered predictions

- P1 (T51 slice identity). In all 36 cells rho_sd_sqrtM, O3_E0_disagreements, the E0/E1/E2/
  O1/O2 p_release, p_wrong, regret, projected and every diag field equal
  `R66_T51_RESULTS.json` exactly.
- P2 (H floor falls at M = 10000, n >= 2000). At H M = 10000 the mean over rho in {0, 1/4, 1/2}
  of E3 regret is <= 0.75 x the E2 mean at n = 2000 (bound 0.0044266; T51 E2 mean 0.0059022)
  and <= 0.75 x the E2 mean at n = 20000 (bound 0.0048718; T51 E2 mean 0.0064957). Same
  bounds for E4.
- P3 (H M = 10000 cell pattern). At H M = 10000, for both n = 2000 and n = 20000:
  (a) rho = 0: E3 regret <= 0.5 x E2 (bounds 0.0015276 / 0.0016804);
  (b) rho = 1/4: E3 regret <= 0.75 x E2 (bounds 0.0058024 / 0.0058714);
  (c) rho = 1/2: E3 regret <= E2 regret + 0.002 (bounds 0.0089147 / 0.0102976);
  (d) rho = 9/10: E3 regret <= 0.001 (E2 = 0).
- P4 (M = 2000 direction). At H M = 2000 the mean over rho in {0, 1/4, 1/2} of E3 regret is
  <= 0.75 x the E2 mean at n = 2000 (bound 0.0114125; T51 E2 mean 0.0152167) and at n = 20000
  (bound 0.0117961; mean 0.0157281); and at rho = 0 E3 regret <= 0.5 x E2 in both n
  (bounds 0.0104643 / 0.0118392). Same for E4.
- P5 (K negative control, n >= 2000). In all eight K cells with n in {2000, 20000} (M in
  {2000, 10000}, rho in {0, 1/2}) E3 and E4 p_release = 0 and regret = 0.
- P6 (n = 200 negative control). At H rho = 1/2, n = 200: E3 regret >= E2 regret at both
  M = 10000 (T51 E2 0.0051546) and M = 2000 (T51 E2 0.0100577); E4 likewise >= E2.
- P7 (projected-branch bias, diagnostic). At H M = 10000: (a) rho = 1/4, n in {2000, 20000}:
  the boundary-branch law-only wrong count of E2 is >= 30% of boundary rows while E3's is
  <= 10%; (b) rho = 0, n in {2000, 20000}: E2's boundary law-only wrong count is >= 3% of
  boundary rows while E3's is <= 5%.

Refutation rule: each prediction is reported PASS / REFUTED / PARTIALLY REFUTED with the
numbers; no prediction, estimator, design or threshold is changed after the run. Stopping
rule: one confirmatory run on the frozen seed and design; failing predictions are reported
as they are, with no extension in this study. Synthetic only; no causal, welfare or
empirical claim.
