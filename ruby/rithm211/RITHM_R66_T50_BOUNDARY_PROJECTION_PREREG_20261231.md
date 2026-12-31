# RITHM-2.11 R66-T50 — Oracle decomposition and boundary-consistent projection for the T49 combined fiber estimator: preregistration (2026-12-31)

Base `WhoSia/RITHM` `main` `ad1e1b6` (T49 handoff). Parents T49
`RITHM_R66_T49_COMBINED_FIBER_20261231.md` §C and §E step 3, T48, T47, T46, T45/T43 fiber. OPEN,
synthetic theory, no participant data. This file is the question, method and refutation rule
committed BEFORE the confirmatory simulation; the result goes to
`RITHM_R66_T50_BOUNDARY_PROJECTION_20261231.md`.

## Question

T49's E1 combined estimator (baseline moments m1, m2 plus a dose-1 reset moment u, two-point
inversion) removed the rho = 0 wrong-world regret at K, but cost 0.003-0.008 regret per deployment
group-period at H (M = 10000) and refuted P5 (the regret bound). T49 §C attributed this H-side loss
to baseline (m1_hat, m2_hat) noise and the q1 = s boundary clipping, not to u_hat, but recorded
"no oracle-(m1, m2) run was made". T50 asks:

1. Does an oracle-(m1, m2) control confirm that the H-side loss comes from the baseline moments and
   not from the reset moment u?
2. Does a boundary-consistent projection (when the unconstrained two-point fit falls below q1 = s,
   set q1 = s and re-solve (q2, w) from the baseline moments m1, m2 instead of clipping q1 and
   keeping the u-driven q2) recover the H-side loss without losing the K fix?

## Frozen exact objects (FACT, computed before the simulation)

- World H: Q in {1/10, 1/2}, weights {1/4, 3/4}; m1 = 2/5, m2 = 19/100, u = 4.
  World K: Q in {1/5, 11/20}, weights {3/7, 4/7}; m1 = 2/5, m2 = 19/100, u = 35/11.
  Common baseline stationary cost 33/20; rho*_H in
  (205414747947416345/576460752303423488, 821658991789665381/2305843009213693952) =
  0.3563377855762418 (T46/T49). Exact C_full(rho; 1):
  H: 0 -> 15599/10010, 1/4 -> 6718087/4140910, 1/2 -> 334151/197990, 9/10 -> 509027/283550;
  K: 0 -> 1366396/799585, 1/2 -> 29461868/16752455.
- Boundary-consistent projection (E2), with s = 1/10. Let (q1, q2, w) be the T49 unconstrained
  two-point solution from (m1, m2, u).
  - If the unconstrained solution is feasible (s <= q1 < q2 <= 1 and 0 <= w <= 1), E2 is identical
    to T49 E1.
  - If q1 < s (and m1 > s), set q1 = s and solve (q2, w) from the two baseline moments:
    q2 = (m2 - s^2)/(m1 - s) - s, w = (q2 - m1)/(q2 - s); accept when s < q2 <= 1 and 0 <= w <= 1.
  - Any other failure (u*m1 - 1 <= 0, P <= 0, discriminant < 0, or an invalid boundary fit) falls
    back to T49's original clipping rule unchanged.
  Exact check: from the common (m1, m2) = (2/5, 19/100) the boundary branch returns q2 = 1/2 and
  w = 1/4, i.e. world H exactly. Baseline moments alone pick the boundary law; that is the T49
  partial-identification fact.

## Estimators (frozen)

All use the T49 baseline estimator (m1_hat, m2_hat, rho_hat; T46/T49) and one dose-1 reset budget
n = 2000 snapshots per replicate (u_hat = (switches/(2n))/s). NaN rho_hat never releases.

- E0 (assume H): release iff rho_hat < rho*_H.
- E1 (T49 combined): T49 invert_float (q-clipping) -> C_full(max(rho_hat, 0) clipped to 0.999;
  mu_hat) < 33/20.
- E2 (boundary-consistent projection): frozen rule above, same release rule.
- O1 (oracle baseline moments): E1 with (m1, m2) fixed at the true (2/5, 19/100) (same in H and K),
  rho_hat and u_hat estimated.
- O2 (oracle reset moment): E1 with u fixed at the true u (4 in H, 35/11 in K), m1_hat, m2_hat,
  rho_hat estimated.
- O3 (all oracle): O1 with u also true; its release decision must equal E0 in every replicate.

## Design

Worlds H and K; rho: H in {0, 1/4, 1/2, 9/10}, K in {0, 1/2}; M in {2000, 10000} group-periods
(groups = M/40, T = 40 scoring periods plus two extra burn-in periods as in T49); replicates 600
(M = 2000) and 300 (M = 10000); seed 20261232; native Ruby `Random.new(seed)` (MT19937), a fresh
stream in each of the 12 cells; draw order frozen in `ruby/rithm211/r66_t50_sim.rb` (same
distribution as T49's simulate_baseline and reset_u, not numpy's bit stream). Regret per deployment
group-period = |C_full(rho_true; mu_true) - 33/20| when the decision is wrong, else 0.

## Pre-registered predictions

- P1 (replication in the native Ruby stream). At H, M = 10000, n = 2000: E1 regret >= 0.004 at
  rho in {0, 1/4, 1/2} and E1 regret - E0 regret >= 0.003 there; at K, M = 10000: E0 releases with
  probability >= 0.9 at rho = 0 and E1 releases with probability <= 0.05 at rho in {0, 1/2}.
- P2 (attribution to baseline moments). At H, M = 10000, n = 2000: O1 regret - E0 regret <= 0.002
  in each rho in {0, 1/4, 1/2}, |P_O1(release) - P_E0(release)| <= 0.05 there, and O1 regret <= 0.6 x
  E1 regret in each of the three cells.
- P3 (the reset moment is not the cause). At H, M = 10000: O2 regret >= 0.7 x E1 regret and
  |P_O2(release) - P_E1(release)| <= 0.05 in each rho in {0, 1/4, 1/2}.
- P4 (E2 keeps the K fix). At K, M = 10000, n = 2000: E2 release probability <= 0.05 at rho in
  {0, 1/2}.
- P5 (E2 recovers the H loss). At H, M = 10000, n = 2000: the mean of E2 regret over rho in
  {0, 1/4, 1/2} is below the mean of E1 regret there, and E2 regret <= E1 regret + 0.002 in each of
  the three cells.
- P6 (M = 2000 direction). At H, M = 2000: E1 regret >= 0.008 at every rho in {0, 1/4, 1/2, 9/10}.
- P7 (oracle-law identity). In the 8 H cells (both M, all four rho), the all-oracle O3 law and E0
  give the same release decision in every replicate (0 disagreements); in the 4 K cells O3 never
  releases (C_full(rho; K) > 33/20 for every rho in [0, 0.999], checked exactly up to 999/1000).

Refutation rule: each prediction is reported PASS / REFUTED / PARTIALLY REFUTED with the numbers; no
prediction, estimator, design or threshold is changed after the run. Stopping rule: one confirmatory
run on the frozen seed and design; failing predictions are reported as they are, with no extension
of replicates or cells in this study (a follow-up would be a new numbered study). Synthetic only;
no causal, welfare-at-collective-level or empirical claim.
