# RITHM-2.11 R66-T49 — Combined Estimator When the Fiber Point (u, v) Is Unknown: preregistration (2026-12-31)

Base `WhoSia/RITHM` `main` `8e8d102` (T48 handoff `68edff2` plus kernel commits that do not touch
`ruby/rithm211`). Parents T48 `RITHM_R66_T48_TIME_LINK_SENSOR_20261229.md` §H step 2, T47 §H step 4,
T46 plug-in estimator, T45/T43 fiber. OPEN, synthetic theory, no participant data. This file is the
question, method and refutation rule committed BEFORE the confirmatory simulation; the result goes
to `RITHM_R66_T49_COMBINED_FIBER_20261231.md`.

## Question

T46-T48 priced rho with the route-A gate law mu known (world H: Q in {1/10, 1/2}, weights
{1/4, 3/4}). The release decision is "release iff C_full(rho; mu) < 33/20" and the baseline cost
33/20 does not depend on mu (baseline switching s = 1/10 is independent of Q). When mu is unknown
the threshold rho*(mu) is unknown too.

1. What does the free baseline trajectory identify about mu, and is that enough for the decision?
2. If reset snapshots at dose d = 1 (T45) supply the fiber coordinate u = E[1/Q], what is the
   combined estimator (baseline time-links for rho and for E[Q], E[Q^2]; reset snapshots for u),
   and how do its decision error and regret compare with the T46 estimator that assumes mu = H?
3. What is the reset budget priced as decision regret per deployment group-period?

## Frozen exact objects (FACT, computed before the simulation)

- Two-point family: mu = {q1 w.p. w, q2 w.p. 1-w}, s <= q1 < q2 <= 1. Write m1 = E[Q], m2 = E[Q^2],
  u = E[1/Q]. With S = q1 + q2 and P = q1 q2: m2 = m1 S - P and u = (S - m1)/P, so
  S = (u m2 - m1)/(u m1 - 1), P = m1 S - m2, q1,2 = (S -/+ sqrt(S^2 - 4P))/2, w = (q2 - m1)/(q2 - q1).
  World H: (m1, m2, u) = (2/5, 19/100, 4) -> S = 3/5, P = 1/20, q = (1/10, 1/2), w = 1/4.
- World K: Q in {1/5, 11/20}, weights {3/7, 4/7}. Same m1 = 2/5 and m2 = 19/100 as H, but
  u = 35/11, v = E[1/Q^2] = 1525/121. K lies on the T43 lower curve v = l(u) inside the fiber;
  H is the fiber corner u = 4, v = 28.
- C_full(0; H) = 15599/10010 = 1.558342 < 33/20 (release is right at rho = 0);
  C_full(0; K) = 1366396/799585 = 1.708881 > 33/20 (release is wrong at rho = 0);
  C_full(1/2; K) = 29461868/16752455 = 1.758660.
- At rho = 0 the baseline law depends on mu only through (m1, m2): each actor's gate indicator on A
  has probability Q - s, two actors in one period see E[(Q-s)^2], and periods are independent. So
  H and K give the same baseline law at rho = 0 and opposite correct decisions: no baseline-only
  rule is right for both. (At rho > 0 third-order cross-lag moments such as E[Q_t^2 Q_{t+1}] carry
  E[Q^3]; this route is not used or tested here.)

## Estimators (frozen)

Baseline (dose 0), M group-periods = G groups x T = 40 periods (T46 design, two extra periods):
- m1_hat = (gate rate per actor-period on A) + s; m2_hat = mean(g1 g2 | both on A) + 2 s m1_hat - s^2;
- V_hat, L_hat and rho_hat = (1-s)^2 L_hat / V_hat exactly as T46 (plug-in; NaN if V_hat <= 0).
Reset snapshots: n independent snapshots, both actors on A, Q ~ mu fresh, dose 1, each actor
switches with probability s/Q; u_hat = (switches / 2n) / s.

- E0 "assume H" (= T46 plug-in): release iff rho_hat < rho*_H = 0.3563377855762418.
- E1 "combined": mu_hat from (m1_hat, m2_hat, u_hat) by the closed form. Projection rule when the
  closed form fails: if u m1 - 1 <= 0 or S^2 < 4P or P <= 0, use the one-point law at
  clip(m1_hat, s, 1); otherwise clip q1, q2 to [s, 1], then w = clip((q2 - m1_hat)/(q2 - q1), 0, 1)
  (one-point law if q1 = q2 after clipping). Release iff C_full(max(rho_hat, 0); mu_hat) < 33/20,
  with C_full evaluated by the 6-state stationary chain in float64 (rho_hat clipped to [0, 0.999];
  NaN rho_hat -> no release).

Design: worlds H (rho in {0, 1/4, 1/2, 9/10}) and K (rho in {0, 1/2}); M in {2000, 10000};
n in {200, 2000, 20000}; replicates 600 (M = 2000) and 300 (M = 10000); seed 20261231, numpy
PCG64, one stream; baseline draws are shared by E0 and E1 within a replicate. Regret per
deployment group-period = |C_full(rho; mu) - 33/20| when the decision is wrong, else 0.

## Pre-registered predictions

- P1 (exact). The closed form returns H and K exactly from their true (m1, m2, u); the exact costs
  above hold; C_full(rho; K) > 33/20 at every rho = i/20, i = 0..19.
- P2 (rho precision). SD(rho_hat) * sqrt(M) at M = 10000, world H, lies within +-15% of the T46
  plug-in values 6.75 / 8.37 / 10.75 / 15.45 at rho = 0 / 1/4 / 1/2 / 9/10.
- P3 (wrong world). In world K at M = 10000, E0 releases with probability >= 0.9 at rho = 0 (so its
  regret is >= 0.9 x 0.058881); E1 releases with probability <= 0.05 at rho in {0, 1/2} for
  n in {2000, 20000}.
- P4 (cost of not knowing mu at H). In world H at M = 10000, |P_E1(release) - P_E0(release)| <= 0.05
  at every rho for n = 20000; for n = 200 the gap exceeds 0.05 at rho = 0 or rho = 1/4.
- P5 (regret at H). In world H at M = 10000, n = 2000: E1 regret <= 2 x E0 regret + 0.002 at every rho.
- P6 (boundary). World H has q1 = s on the projection boundary: the projection fraction for E1 at
  M = 10000, n = 20000 is between 0.2 and 0.8 in world H and <= 0.05 in world K.

Refutation rule: each prediction is reported PASS / REFUTED / PARTIALLY REFUTED with the numbers;
no prediction, estimator, design or threshold is changed after the run. Synthetic only; no causal,
welfare-at-collective-level or empirical claim.
