# RITHM-2.11 R66-T47 — Positive-Dose Joint Sensor Under Persistent Shocks: preregistration (2026-12-26)

Base `WhoSia/RITHM` `main` `50abf02` (T46 handoff). Parent T46
`RITHM_R66_T46_FINITE_PERSISTENCE_20261225.md`; T45 `RITHM_R66_T45_FULL_FIBER_DECISION_20261202.md`;
T43 joint fiber `RITHM_R66_T43_SHARP_MOMENTS_20261202.md`. OPEN, synthetic theory, no participant
data. T46 next step 1 asked for a combined reset/time-link sensor with measurement cost. This is
the question, method and refutation rule committed BEFORE the confirmatory simulation; the
result is written in `RITHM_R66_T47_POSITIVE_DOSE_SENSOR_20261226.md`.

## Question

World H (T45/T46): two actors, route-A gate Q in {1/10, 1/2} with weights {1/4, 3/4}, route-B
gate 3/10, baseline switch s=1/10, baseline stationary cost 33/20 for every rho. The common
shock z persists with probability rho and is redrawn from the world weights otherwise. T45 proved
reset snapshots have the same law for all rho; T46 showed the free baseline gate-link sensor gives
SD(rho_hat)*sqrt(N) = 6.58-8.68 and needs N ~ 10^4-10^5 group-periods for the binary release
decision (release dose 1 iff rho < rho* = 0.3563377855762418).

At a POSITIVE dose d along the NATURAL trajectory (no reset), the two-actor observation of each
group-period depends on rho. Condition on periods where both actors are on route A (n=2); let
a = P(actor switches | n=2) and c = P(both switch | n=2). T43 inverted (a, c) to the fiber point
(u, v) under fresh shocks (rho=0). Ask:

1. What are the exact conditional moments a_star(d, rho), c_star(d, rho), the apparent T43 fiber
   point (u_app, v_app) and the fiber excess v_app - h(u_app) that a memoryless reader obtains
   from a persistent natural trajectory?
2. What is the exact per-group-period precision SD(rho_hat)*sqrt(M) of the rho estimator from
   this conditional joint sensor, and from the unconditional switch-count sensor K (0/1/2)?
3. Priced in the same welfare units (per-group-period stationary cost C_d(rho) - 33/20), can a
   positive-dose measurement lower the total welfare cost of the release decision relative to the
   free baseline time-link sensor?

No empirical data, no participant data, no causal claim. Synthetic exact arithmetic and
fixed-seed simulation only.

## Frozen exact objects (deterministic, Fraction, computed from the world-H model)

Conditional joint moments on n=2 periods, 1{n=2} weighting by pi(n=2):
a_star = sum_z pi(2,z) a_z / pi(2), c_star = sum_z pi(2,z) a_z^2 / pi(2), with a_z = S(q_z + d(1-q_z))/q_z.
T43 inversion: u_app = (10 a_star - 1 + d)/d, v_app = (100 c_star - (1-d)^2 - 2 d (1-d) u_app)/d^2,
fiber bounds l(u) = (19u^2 - 80u + 100)/3 <= v <= h(u) = (-2u^2 + 61u - 128)/3, 19/7 <= u <= 4.

| d | rho | C_d(rho) exact | w = C_d - 33/20 | a_star | da_star/drho |
|---|---:|---|---:|---:|---:|
| 1/4 | 0 | 618799/394600 | -0.081832 | 7/40 = 0.1750000 | -5673/400000 = -0.0141825 |
| 1/4 | 1/4 | 3356260358189/2122571597540 | -0.068776 | 0.1709316 | -0.0186774 |
| 1/4 | 1/2 | 635010212189/396964109540 | -0.050333 | 0.1654489 | -0.0257608 |
| 1/4 | 3/4 | 10692866431/6569179660 | -0.022268 | 0.1576370 | -0.0379259 |
| 1/4 | 9/10 | 37340020063/22590127180 | +0.002935 | 0.1511061 | -0.0499997 |
| 1/2 | 0 | 33364/21595 | -0.105013 | 1/4 = 0.2500000 | -243/4600 = -0.0528261 |
| 1/2 | 1/4 | 20281347013/12858012628 | -0.072669 | 0.2358537 | -0.0605989 |
| 1/2 | 1/2 | 4416087565/2729658388 | -0.032183 | 0.2195554 | -0.0701190 |
| 1/2 | 3/4 | 5807639/3477788 | +0.019923 | 0.2006040 | -0.0819292 |
| 1/2 | 9/10 | 355346959/207924316 | +0.059021 | 0.1876927 | -0.0904198 |
| 1 | 0 | 15599/10010 | -0.091658 | 2/5 = 0.4000000 | -402/2375 = -0.1692632 |
| 1 | 1/4 | 6718087/4140910 | -0.027630 | 0.3585716 | -0.1625740 |
| 1 | 1/2 | 334151/197990 | +0.037717 | 0.3185236 | -0.1581617 |
| 1 | 3/4 | 17141/9770 | +0.104452 | 0.2793255 | -0.1557358 |
| 1 | 9/10 | 509027/283550 | +0.145193 | 0.2560169 | -0.1551507 |

Apparent T43 fiber point and excess (exact; feasible iff 19/7 <= u <= 4 and l(u) <= v <= h(u)):

| d | rho | u_app | v_app | h(u_app) | excess v_app - h(u_app) | feasible |
|---|---:|---:|---:|---:|---:|---|
| 1/4 | 0 | 4 | 28 | 28 | 0 | yes |
| 1/4 | 1/4 | 3.837266 | 26.047187 | 25.541328 | +0.505858 | no |
| 1/4 | 1/2 | 3.617957 | 23.415487 | 22.172054 | +1.243433 | no |
| 1/4 | 3/4 | 3.305481 | 19.665766 | 17.260636 | +2.405130 | no |
| 1/4 | 9/10 | 3.044244 | 16.530929 | 13.054682 | +3.476247 | no |
| 1/2 | 0 | 4 | 28 | 28 | 0 | yes |
| 1/2 | 1/4 | 3.717074 | 24.604893 | 23.702752 | +0.902141 | no |
| 1/2 | 1/2 | 3.391107 | 20.693286 | 18.619441 | +2.073845 | no |
| 1/2 | 3/4 | 3.012080 | 16.144954 | 12.530535 | +3.614419 | no |
| 1/2 | 9/10 | 2.753854 | 13.046251 | 8.272561 | +4.773690 | no |
| 1 | 0 | 4 | 28 | 28 | 0 | yes |
| 1 | 1/4 | 3.585716 | 23.028592 | 21.671319 | +1.357273 | no |
| 1 | 1/2 | 3.185236 | 18.222833 | 15.335981 | +2.886852 | no |
| 1 | 3/4 | 2.793255 | 13.519058 | 8.928000 | +4.591058 | no |
| 1 | 9/10 | 2.560169 | 10.722024 | 5.020454 | +5.701570 | no |

Exact per-group-period precision (delta method; exact long-run variance of the Markov additive
functional via Poisson equation on the 6-state chain; c = SD(rho_hat)*sqrt(M), so smaller is
better): conditional joint sensor (both-on-A periods, 2 actor switch indicators per period)
c_cond: d=1/4 40.63 / 30.44 / 21.76 / 14.64 / 11.34; d=1/2 13.16 / 11.13 / 9.33 / 7.79 / 7.24;
d=1 5.15 / 5.09 / 4.98 / 4.90 / 5.14 (rho = 0, 1/4, 1/2, 3/4, 9/10). Unconditional switch-count
sensor K: d=1 7.24 / 7.35 / 7.72 / 8.80 / 11.37; d=1/2 23.53 / 19.24 / 15.60 / 12.86 / 12.62;
d=1/4 78.34 / 57.09 / 39.39 / 25.39 / 19.46. For reference T46 baseline gate-link sensor:
6.58-8.68 (simulation, dose 0, zero measurement welfare change).

## Estimators and design (fixed before the confirmatory run)

- Natural-trajectory simulator at constant dose (T45/T46 world-H transition; switch probability
  a_z on A, b on B; z persists with probability rho; baseline state distribution uniform routes
  and world weights for z).
- T = 40 periods; M group-periods in {2000, 10000} (G = M/40 = 50, 250); dose d in {1/4, 1/2, 1};
  rho in {0, 1/4, 1/2, 9/10}; replicates 1500 (M=2000) and 800 (M=10000); numpy PCG64, one
  stream, seed 20261228.
- Per replicate: a_hat = (switches among both-on-A periods) / (2 * count both-on-A periods),
  c_hat = (both-switch periods) / (count both-on-A periods); rho_hat = a_star_d^{-1}(a_hat)
  evaluated on a 2001-point exact-float table with linear extrapolation outside [0, 0.9995]
  (no clamping at 0 or 1); apparent fiber by the exact T43 inversion; decision release iff
  rho_hat < rho*; T46 decision regret; measurement-phase welfare change M * (C_d(rho) - 33/20).
- Reported per cell: bias, SD (ddof=1), SD*sqrt(M), 5/50/95% quantiles, P(release), expected
  regret, measurement loss, total loss, mean excess, infeasible fraction.
- Deterministic exact checks on a 200-step rho grid (i/200, i=0..199): a_star strictly decreasing,
  da_star/drho < 0, fiber feasible only at rho = 0.

## Predictions and refutation rule

- P1 (delta method): at M=10000 simulated SD(rho_hat)*sqrt(M) is within +-20% of c_cond in every
  cell; at M=2000 every d in {1/2, 1} cell is within +-15%; at M=2000 the d=1/4, rho in {1/2, 9/10}
  cells exceed c_cond by more than 15% (predicted curvature inflation at SD(rho_hat) > 0.2).
  Refuted otherwise.
- P2 (bias): at M=10000 |mean(rho_hat) - rho| < 0.03 in every d in {1/2, 1} cell; for d=1/4 at
  least one rho > 0 cell has |bias| > 0.02. Refuted otherwise.
- P3 (decision): at M=10000 wrong-decision probability <= 10% for d=1 at rho in {1/4, 1/2} and
  > 15% for d=1/4 at rho in {1/4, 1/2}; P(release) is nonincreasing in rho in every (d, M) block.
  Refuted otherwise.
- P4 (apparent fiber): exact (u_app, v_app) = (4, 28) at rho=0 for every d and excess > 0
  (infeasible) at every rho > 0 on the 200-step grid; in simulation at M=10000 mean excess is
  positive in every rho > 0 cell, within +-15% of exact excess for d in {1/2, 1} at rho in
  {1/2, 9/10}, and within +-0.5 of 0 at rho=0. Refuted otherwise.
- P5 (cost): w_d(rho) = C_d(rho) - 33/20 has the exact sign pattern of the table (negative only at
  (1, 1/4); (1/2, 1/4), (1/2, 1/2); (1/4, 1/4), (1/4, 1/2), (1/4, 3/4)). At M=10000, every cell
  with w > 0 has measurement loss >= 100x the expected decision regret, and loss >= 1000 at
  (d=1, rho=9/10); matching the T46 N=10000 baseline precision at rho=1/4 (c_A = 7.18) needs
  M = (5.09/7.18)^2 * 10000 = 5025 dose-1 group-periods, costing ~ +189 at rho=1/2 and ~ +730 at
  rho=9/10 and ~ -139 at rho=1/4. Refuted otherwise.
- P6 (exact monotonicity): a_star is strictly decreasing and da_star/drho < 0 on the 200-step grid
  for each d, and the T43 fiber is feasible only at rho=0. Refuted otherwise.
- P7 (efficiency ranking, exact): c_cond(d=1) < c_k(d=1) < c_cond(d=1/2) in the grid, and
  c_cond(d=1) is below the T46 baseline band 6.58-8.68 at every grid rho. Refuted otherwise.

No re-seeding, no post-hoc change of estimator, thresholds or design. Every failed prediction is
reported in the result note. 2.11 stays OPEN; all scientific HOLDs remain.
